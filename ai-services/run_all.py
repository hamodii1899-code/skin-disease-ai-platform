import ast
import importlib.util
import os
import signal
import socket
import sys
import time
import traceback
import multiprocessing as mp

SKIP_DIR_NAMES = {
    "__pycache__",
    ".git",
    ".hg",
    ".svn",
    ".idea",
    ".vscode",
    ".venv",
    "venv",
    "env",
    ".env",
    "node_modules",
    "dist",
    "build",
    "site-packages",
    "chatbot_env",
}


def should_skip_dir(name):
    return name in SKIP_DIR_NAMES


def iter_python_files(root_dir):
    for dirpath, dirnames, filenames in os.walk(root_dir):
        dirnames[:] = [d for d in dirnames if not should_skip_dir(d)]
        for filename in filenames:
            if not filename.endswith(".py"):
                continue
            if filename == "run_all.py":
                continue
            yield os.path.join(dirpath, filename)


def is_flask_constructor(call_node):
    if not isinstance(call_node, ast.Call):
        return False
    func = call_node.func
    if isinstance(func, ast.Name) and func.id == "Flask":
        return True
    if isinstance(func, ast.Attribute) and func.attr == "Flask":
        return True
    return False


def extract_target_names(target):
    names = []
    if isinstance(target, ast.Name):
        names.append(target.id)
    elif isinstance(target, (ast.Tuple, ast.List)):
        for elt in target.elts:
            names.extend(extract_target_names(elt))
    return names


class FlaskAppFinder(ast.NodeVisitor):
    def __init__(self):
        self.app_names = set()

    def visit_Assign(self, node):
        if is_flask_constructor(node.value):
            for target in node.targets:
                self.app_names.update(extract_target_names(target))
        self.generic_visit(node)

    def visit_AnnAssign(self, node):
        if node.value and is_flask_constructor(node.value):
            self.app_names.update(extract_target_names(node.target))
        self.generic_visit(node)


def find_flask_app_names(source, file_path):
    try:
        tree = ast.parse(source, filename=file_path)
    except Exception:
        return []
    finder = FlaskAppFinder()
    finder.visit(tree)
    return sorted(finder.app_names)


def discover_services(root_dir):
    services = []
    seen_labels = set()

    for file_path in iter_python_files(root_dir):
        try:
            with open(file_path, "r", encoding="utf-8") as f:
                source = f.read()
        except Exception:
            try:
                with open(file_path, "r", encoding="latin-1") as f:
                    source = f.read()
            except Exception:
                continue

        app_names = find_flask_app_names(source, file_path)
        if not app_names:
            continue

        rel_path = os.path.relpath(file_path, root_dir)
        parts = rel_path.split(os.sep)
        service_name = parts[0] if len(parts) > 1 else os.path.splitext(parts[0])[0]
        module_base = os.path.splitext(os.path.basename(file_path))[0]

        for app_name in app_names:
            label = f"{service_name}/{module_base}:{app_name}"
            if label in seen_labels:
                suffix = 2
                while f"{label}-{suffix}" in seen_labels:
                    suffix += 1
                label = f"{label}-{suffix}"
            seen_labels.add(label)
            services.append(
                {
                    "label": label,
                    "module_path": file_path,
                    "app_names": [app_name],
                }
            )

    return services


def is_flask_like(obj):
    run_attr = getattr(obj, "run", None)
    route_attr = getattr(obj, "route", None)
    return callable(run_attr) and callable(route_attr)


def import_module_from_path(module_path):
    module_name = f"_service_{abs(hash(module_path))}_{os.getpid()}"
    spec = importlib.util.spec_from_file_location(module_name, module_path)
    if spec is None or spec.loader is None:
        raise ImportError(f"Unable to load module from {module_path}")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def iter_possible_venv_dirs(service_dir):
    candidates = ["venv", ".venv", "env", ".env", "chatbot_env"]
    for name in candidates:
        path = os.path.join(service_dir, name)
        if os.path.isdir(path):
            yield path


def find_site_packages(venv_dir):
    site_packages = []
    win_path = os.path.join(venv_dir, "Lib", "site-packages")
    if os.path.isdir(win_path):
        site_packages.append(win_path)

    lib_root = os.path.join(venv_dir, "lib")
    if os.path.isdir(lib_root):
        for entry in os.listdir(lib_root):
            if not entry.startswith("python"):
                continue
            sp_path = os.path.join(lib_root, entry, "site-packages")
            if os.path.isdir(sp_path):
                site_packages.append(sp_path)
    return site_packages


def extend_sys_path_for_service(service_dir):
    for venv_dir in iter_possible_venv_dirs(service_dir):
        for site_dir in find_site_packages(venv_dir):
            if site_dir not in sys.path:
                sys.path.insert(0, site_dir)


def resolve_flask_app(module, app_names):
    for name in app_names:
        if hasattr(module, name):
            candidate = getattr(module, name)
            if is_flask_like(candidate):
                return candidate
    for candidate in vars(module).values():
        if is_flask_like(candidate):
            return candidate
    return None


def run_service(module_path, app_names, port, label):
    module_dir = os.path.dirname(module_path)
    os.chdir(module_dir)
    if module_dir not in sys.path:
        sys.path.insert(0, module_dir)
    extend_sys_path_for_service(module_dir)

    try:
        module = import_module_from_path(module_path)
    except Exception as exc:
        print(f"[{label}] Import failed: {exc}")
        traceback.print_exc()
        return

    app = resolve_flask_app(module, app_names)
    if app is None:
        print(f"[{label}] No Flask app object found in module")
        return

    print(f"[{label}] Running on port {port}")
    try:
        app.run(host="0.0.0.0", port=port, debug=False, use_reloader=False)
    except Exception as exc:
        print(f"[{label}] Service crashed: {exc}")
        traceback.print_exc()


def get_free_port(used_ports):
    while True:
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
            sock.bind(("127.0.0.1", 0))
            port = sock.getsockname()[1]
        if port not in used_ports:
            return port


def install_signal_handlers(shutdown_flag):
    def handler(_signum, _frame):
        shutdown_flag["stop"] = True

    signal.signal(signal.SIGINT, handler)
    try:
        signal.signal(signal.SIGTERM, handler)
    except Exception:
        pass


def main():
    root_dir = os.path.dirname(os.path.abspath(__file__))
    services = discover_services(root_dir)
    if not services:
        print("No Flask services found.")
        return

    used_ports = set()
    processes = {}

    for spec in services:
        port = get_free_port(used_ports)
        used_ports.add(port)
        proc = mp.Process(
            target=run_service,
            args=(spec["module_path"], spec["app_names"], port, spec["label"]),
            daemon=False,
        )
        proc.start()
        processes[spec["label"]] = {"process": proc, "port": port}
        print(f"{spec['label']} -> http://localhost:{port}")

    shutdown_flag = {"stop": False}
    install_signal_handlers(shutdown_flag)

    try:
        while processes and not shutdown_flag["stop"]:
            for label in list(processes.keys()):
                proc = processes[label]["process"]
                if not proc.is_alive():
                    exit_code = proc.exitcode
                    print(f"[{label}] Exited with code {exit_code}")
                    processes.pop(label, None)
            time.sleep(0.5)
    finally:
        for data in processes.values():
            proc = data["process"]
            if proc.is_alive():
                proc.terminate()
        for data in processes.values():
            proc = data["process"]
            proc.join(timeout=5)


if __name__ == "__main__":
    mp.set_start_method("spawn", force=True)
    main()
