from flask import Flask, request, jsonify
import ast, subprocess, sys, os, re, tempfile, importlib

app = Flask(__name__)

COMMON_PACKAGES = {
    'RPi':        'RPi.GPIO',
    'gpiozero':   'gpiozero',
    'picamera':   'picamera',
    'picamera2':  'picamera2',
    'smbus':      'smbus2',
    'smbus2':     'smbus2',
    'serial':     'pyserial',
    'cv2':        'opencv-python',
    'numpy':      'numpy',
    'pandas':     'pandas',
    'requests':   'requests',
    'flask':      'flask',
    'pygame':     'pygame',
    'PIL':        'Pillow',
}

UPLOAD_DIR = os.path.expanduser('~/uploaded_programs')
os.makedirs(UPLOAD_DIR, exist_ok=True)

from typing import Tuple, List
import json

def auto_fix_code(code: str) -> Tuple[str, List[str]]:
    """
    Attempt to auto-fix common issues produced by visual programming converters.
    Returns (fixed_code, list_of_fixes_applied).
    """
    fixes = []
    lines = code.splitlines()
    fixed_lines = []

    for i, line in enumerate(lines):
        original = line

        line = line.rstrip()

        line = line.replace('\r', '')

        for curly, straight in [('"', '"'), ('"', '"'), (''', "'"), (''', "'")]:
            if curly in line:
                line = line.replace(curly, straight)
                fixes.append(f'Line {i+1}: replaced curly quotes with straight quotes')

        stripped = line.strip()
        control_keywords = ('if ', 'elif ', 'else', 'for ', 'while ',
                            'def ', 'class ', 'try', 'except', 'finally',
                            'with ')
        if any(stripped.startswith(kw) for kw in control_keywords):
            # Only add colon if line doesn't already end with one or a backslash
            if stripped and not stripped.endswith(':') and not stripped.endswith('\\'):
                # Don't add colons to lines with assignments (e.g., "if x = 5")
                if '=' not in stripped.split('#')[0] or stripped.startswith(('def ', 'class ')):
                    line = line.rstrip() + ':'
                    fixes.append(f'Line {i+1}: added missing colon')

        fixed_lines.append(line)
        if line != original:
            if not any(f'Line {i+1}' in f for f in fixes):
                fixes.append(f'Line {i+1}: whitespace cleaned')

    collapsed = []
    blank_count = 0
    for line in fixed_lines:
        if line.strip() == '':
            blank_count += 1
            if blank_count <= 2:
                collapsed.append(line)
        else:
            blank_count = 0
            collapsed.append(line)

    fixed_code = '\n'.join(collapsed)
    if not fixed_code.endswith('\n'):
        fixed_code += '\n'

    return fixed_code, fixes


def extract_imports(code: str) -> list[str]:
    modules = []
    try:
        tree = ast.parse(code)
        for node in ast.walk(tree):
            if isinstance(node, ast.Import):
                for alias in node.names:
                    modules.append(alias.name.split('.')[0])
            elif isinstance(node, ast.ImportFrom):
                if node.module:
                    modules.append(node.module.split('.')[0])
    except SyntaxError:
        for match in re.finditer(r'^\s*(?:import|from)\s+(\w+)', code, re.MULTILINE):
            modules.append(match.group(1))
    return list(set(modules))


def check_and_install_dependencies(modules: list[str]) -> dict:
    if hasattr(sys, 'stdlib_module_names'):
        stdlib = set(sys.stdlib_module_names)
    else:
        # Hardcoded stdlib for Python 3.9 — matches RPi OS Bullseye exactly
        stdlib = {
            'abc', 'aifc', 'argparse', 'array', 'ast', 'asynchat', 'asyncio',
            'asyncore', 'atexit', 'audioop', 'base64', 'bdb', 'binascii',
            'binhex', 'bisect', 'builtins', 'bz2', 'calendar', 'cgi', 'cgitb',
            'chunk', 'cmath', 'cmd', 'code', 'codecs', 'codeop', 'collections',
            'colorsys', 'compileall', 'concurrent', 'configparser', 'contextlib',
            'contextvars', 'copy', 'copyreg', 'cProfile', 'csv', 'ctypes',
            'curses', 'dataclasses', 'datetime', 'dbm', 'decimal', 'difflib',
            'dis', 'doctest', 'email', 'encodings', 'enum', 'errno',
            'faulthandler', 'fcntl', 'filecmp', 'fileinput', 'fnmatch',
            'fractions', 'ftplib', 'functools', 'gc', 'getopt', 'getpass',
            'gettext', 'glob', 'grp', 'gzip', 'hashlib', 'heapq', 'hmac',
            'html', 'http', 'idlelib', 'imaplib', 'imghdr', 'imp',
            'importlib', 'inspect', 'io', 'ipaddress', 'itertools', 'json',
            'keyword', 'lib2to3', 'linecache', 'locale', 'logging', 'lzma',
            'mailbox', 'mailcap', 'marshal', 'math', 'mimetypes', 'mmap',
            'modulefinder', 'multiprocessing', 'netrc', 'nis', 'nntplib',
            'numbers', 'operator', 'optparse', 'os', 'ossaudiodev',
            'pathlib', 'pdb', 'pickle', 'pickletools', 'pipes', 'pkgutil',
            'platform', 'plistlib', 'poplib', 'posix', 'posixpath', 'pprint',
            'profile', 'pstats', 'pty', 'pwd', 'py_compile', 'pyclbr',
            'pydoc', 'queue', 'quopri', 'random', 're', 'readline',
            'reprlib', 'resource', 'rlcompleter', 'runpy', 'sched',
            'secrets', 'select', 'selectors', 'shelve', 'shlex', 'shutil',
            'signal', 'site', 'smtpd', 'smtplib', 'sndhdr', 'socket',
            'socketserver', 'spwd', 'sqlite3', 'sre_compile', 'sre_constants',
            'sre_parse', 'ssl', 'stat', 'statistics', 'string', 'stringprep',
            'struct', 'subprocess', 'sunau', 'symtable', 'sys', 'sysconfig',
            'syslog', 'tabnanny', 'tarfile', 'telnetlib', 'termios', 'test',
            'textwrap', 'threading', 'time', 'timeit', 'tkinter', 'token',
            'tokenize', 'trace', 'traceback', 'tracemalloc', 'tty', 'turtle',
            'turtledemo', 'types', 'typing', 'unicodedata', 'unittest',
            'urllib', 'uu', 'uuid', 'venv', 'warnings', 'wave', 'weakref',
            'webbrowser', 'wsgiref', 'xdrlib', 'xml', 'xmlrpc', 'zipapp',
            'zipfile', 'zipimport', 'zlib', '_thread',
        }
    
    missing, installed, unavailable, skipped = [], [], [], []

    for mod in modules:
        if mod in stdlib:
            skipped.append(mod)
            continue
        try:
            importlib.import_module(mod)
            skipped.append(mod)
        except ImportError:
            missing.append(mod)

    for mod in missing:
        pip_name = COMMON_PACKAGES.get(mod, mod)
        try:
            result = subprocess.run(
                [sys.executable, '-m', 'pip', 'install', pip_name],
                capture_output=True, text=True, timeout=60
            )
            if result.returncode == 0:
                installed.append(f'{mod} (via {pip_name})')
            else:
                unavailable.append(f'{mod}: {result.stderr.strip()[:120]}')
        except Exception as e:
            unavailable.append(f'{mod}: {str(e)}')

    return {
        'missing':     missing,
        'installed':   installed,
        'unavailable': unavailable,
        'skipped':     skipped,
    }


@app.route('/upload', methods=['POST'])
def upload():
    from datetime import datetime

    # Get code from request
    raw_code = request.get_data(as_text=True)
    
    # Parse JSON body and unescape if needed
    try:
        body = json.loads(raw_code)
        code = body.get('code', raw_code)
        code = code.replace('\\n', '\n').replace('\\t', '\t')
    except (json.JSONDecodeError, AttributeError):
        code = raw_code  # treat as raw Python if not JSON
    
    # Auto-fix code
    fixed_code, fixes_applied = auto_fix_code(code)
    
    # Check for syntax errors
    syntax_error = None
    try:
        ast.parse(fixed_code)
    except SyntaxError as e:
        syntax_error = _suggest_fix(e, fixed_code)
        return jsonify({
            'status': 'syntax_error',
            'error': syntax_error,
            'line': e.lineno,
            'fixes_applied': fixes_applied,
            'fixed_code': fixed_code,
        })
    
    # Extract imports
    modules = extract_imports(fixed_code)
    
    # Check and install dependencies
    dep_report = check_and_install_dependencies(modules)
    
    timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
    filename = request.headers.get('X-Filename') or f'program_{timestamp}.py'
    save_path = os.path.join(UPLOAD_DIR, filename)

    # Save permanently
    with open(save_path, 'w', encoding='utf-8') as f:
        f.write(fixed_code)

    # Execute from saved path
    status = 'success'
    result = None
    try:
        result = subprocess.run(
            [sys.executable, save_path],
            capture_output=True, text=True, timeout=30
        )
    except subprocess.TimeoutExpired:
        status = 'timeout'
        result = type('obj', (object,), {'stdout': '', 'stderr': 'Execution timed out after 30 seconds'})()
    except Exception as e:
        status = 'error'
        result = type('obj', (object,), {'stdout': '', 'stderr': str(e)})()
    finally:
        pass  # File is kept intentionally
        
    return jsonify({
        'status':        status,
        'stdout':        result.stdout,
        'stderr':        result.stderr,
        'fixes_applied': fixes_applied,
        'dependencies':  dep_report,
        'warnings':      dep_report['unavailable'],
        'fixed_code':    fixed_code,
        'saved_path':    save_path,      # ← new
    })


def _suggest_fix(error: SyntaxError, code: str) -> str:
    msg = error.msg.lower()
    lines = code.splitlines()
    problem_line = lines[error.lineno - 1] if error.lineno and error.lineno <= len(lines) else ''

    if 'unexpected eof' in msg or 'expected an indented block' in msg:
        return 'A code block is empty or missing. Check if a def/if/for/while body is missing.'
    if 'invalid syntax' in msg and problem_line.strip().startswith('print '):
        return f'Line {error.lineno}: Use print() with parentheses — Python 3 syntax.'
    if 'invalid syntax' in msg:
        return f'Line {error.lineno}: `{problem_line.strip()}` — check for missing colons, unmatched brackets, or bad indentation.'
    if 'unindent' in msg or 'indent' in msg:
        return 'Indentation error — check that blocks are consistently indented with spaces (not tabs mixed with spaces).'
    return f'Line {error.lineno}: {error.msg}'


if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)