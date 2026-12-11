"""Open a window/tab/OS window that keeps the current venv and directory.

The shell reports $VIRTUAL_ENV in the "venv" user variable (see ~/.zshrc);
the new shell receives it as KITTY_VENV and activates it.
"""
from kittens.tui.handler import result_handler


def main(args):
    pass


@result_handler(no_ui=True)
def handle_result(args, answer, target_window_id, boss):
    window = boss.window_id_map.get(target_window_id)
    if window is None:
        return
    cmd = ['launch', f'--type={args[1]}', '--cwd=current']
    venv = window.user_vars.get('venv')
    if venv:
        cmd.append(f'--env=KITTY_VENV={venv}')
    boss.call_remote_control(window, tuple(cmd))
