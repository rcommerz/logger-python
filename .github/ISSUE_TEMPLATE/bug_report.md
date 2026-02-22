---
name: Bug Report
about: Report a bug to help us improve
title: '[BUG] '
labels: bug
assignees: ''
---

## Bug Description

A clear and concise description of what the bug is.

## To Reproduce

Steps to reproduce the behavior:

1. Initialize logger with '...'
2. Call method '....'
3. See error

## Expected Behavior

A clear and concise description of what you expected to happen.

## Actual Behavior

What actually happened.

## Code Sample

```python
# Minimal code to reproduce the issue
from rcommerz_logger import Logger, LoggerConfig

Logger.initialize(LoggerConfig(
    service_name="test",
    service_version="1.0.0",
    env="production"
))

# Your code here
```

## Error Output

```
Paste the full error traceback here
```

## Environment

- **Python Version**: [e.g., 3.12]
- **Package Version**: [e.g., 1.0.0]
- **OS**: [e.g., Ubuntu 22.04, macOS 14, Windows 11]
- **Framework**: [e.g., FastAPI 0.109.0, or None]

## Additional Context

Add any other context about the problem here.

## Logs

```json
// Paste relevant log output
```

## Possible Solution

If you have suggestions on how to fix the bug, please describe them here.
