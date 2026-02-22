# Quick Start: Publishing to PyPI

## TL;DR for Experienced Maintainers

```bash
# Clean, test, build, and publish
rm -rf dist/ build/ *.egg-info
pytest --cov=rcommerz_logger
python -m build
twine check dist/*
twine upload dist/*
git tag -a v1.0.0 -m "Release 1.0.0"
git push origin v1.0.0
```

## First Time Setup

1. **Install tools:**
   ```bash
   pip install build twine
   ```

2. **Get PyPI token:**
   - Go to https://pypi.org/manage/account/token/
   - Create token
   - Save to `~/.pypirc`:
     ```ini
     [pypi]
     username = __token__
     password = pypi-YOUR_TOKEN_HERE
     ```

3. **Set permissions:**
   ```bash
   chmod 600 ~/.pypirc
   ```

## Publishing Steps

### 1. Update Version
Edit version in `setup.py`, `pyproject.toml`, and `src/__init__.py`

### 2. Test
```bash
pytest --cov=rcommerz_logger
# Must show: 69 passed, 100% coverage
```

### 3. Build
```bash
rm -rf dist/
python -m build
```

### 4. Check
```bash
twine check dist/*
# Must show: PASSED
```

### 5. Upload
```bash
twine upload dist/*
```

### 6. Tag
```bash
git tag -a v1.0.0 -m "Release 1.0.0"
git push origin v1.0.0
```

## Testing on TestPyPI First (Recommended)

```bash
# Upload to test
twine upload --repository testpypi dist/*

# Test install
pip install --index-url https://test.pypi.org/simple/ \
  --extra-index-url https://pypi.org/simple/ \
  rcommerz-logger-python

# If OK, upload to production
twine upload dist/*
```

## Common Issues

**"File already exists"** → Increment version number

**"Invalid or non-existent authentication"** → Check `~/.pypirc`

**Tests fail** → DO NOT publish, fix tests first

For detailed guide, see [PUBLISHING.md](PUBLISHING.md)
