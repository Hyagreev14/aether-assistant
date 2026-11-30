import pytest

from app.core.permissions import PermissionRequired, require_confirmation


def test_sensitive_action_requires_confirmation() -> None:
    with pytest.raises(PermissionRequired):
        require_confirmation("delete a file")
