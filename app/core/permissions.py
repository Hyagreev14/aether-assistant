"""Central place for future action permission checks."""


class PermissionRequired(PermissionError):
    """Raised when an action needs explicit user approval."""


def require_confirmation(action_description: str) -> None:
    """Placeholder guard: sensitive actions need UI confirmation."""
    raise PermissionRequired(
        f"Explicit user confirmation is required before: {action_description}"
    )
