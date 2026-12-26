"""Arch Linux diagnostics and 5.2 Compose routing without a Docker daemon."""

import subprocess
import unittest
from unittest.mock import patch

import test_windows_manager as helpers

manage = helpers.manage


class LinuxManagerTests(unittest.TestCase):
    setUp = helpers.ManagerTests.setUp

    @patch.object(manage.sys, 'platform', 'linux')
    def test_doctor_identifies_missing_docker_and_socket_permissions(self):
        with patch.object(manage.shutil, 'which', return_value=None):
            with self.assertRaisesRegex(ValueError, 'Arch Linux'):
                self.manager.doctor()

        def docker(args, **kwargs):
            if args[1] == 'info':
                raise subprocess.CalledProcessError(1, args, stderr='permission denied on Docker socket')

        with patch.object(manage.shutil, 'which', return_value='/usr/bin/docker'):
            with patch.object(self.manager, 'run', side_effect=docker):
                with self.assertRaisesRegex(ValueError, 'Check Docker socket permissions'):
                    self.manager.doctor()
        self.assertFalse((self.root / '.env').exists())
