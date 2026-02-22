# GitHub Actions Setup Guide

This guide explains how to configure GitHub Actions for automatic publishing of the rcommerz-logger-python package.

## Overview

We've created four GitHub Actions workflows:

1. **publish.yml** - Automatically publishes to PyPI on version tags
2. **test.yml** - Runs tests on every push and PR
3. **release-drafter.yml** - Automatically drafts releases
4. **dependabot.yml** - Keeps dependencies up to date

## Setup Steps

### 1. Create GitHub Repository

If you haven't already, push the package to GitHub:

```bash
cd packages/logger-python

# Initialize git if needed
git init
git add .
git commit -m "Initial commit: rcommerz-logger-python v1.0.0"

# Create repository on GitHub (rcommerz/logger-python)
# Then push:
git remote add origin https://github.com/rcommerz/logger-python.git
git branch -M main
git push -u origin main
```

### 2. Configure PyPI API Token

#### Option A: Using API Token (Recommended for now)

1. **Create PyPI API Token**:
   - Go to <https://pypi.org/manage/account/token/>
   - Click "Add API token"
   - Token name: `github-actions-logger-python`
   - Scope: "Entire account" or specific to "rcommerz-logger-python" (after first upload)
   - Copy the token (starts with `pypi-`)

2. **Add Secret to GitHub**:
   - Go to your GitHub repository settings
   - Navigate to: **Settings → Secrets and variables → Actions**
   - Click **"New repository secret"**
   - Name: `PYPI_API_TOKEN`
   - Value: Paste your PyPI token
   - Click **"Add secret"**

#### Option B: Trusted Publishing (Recommended for future)

PyPI Trusted Publishing is more secure (no tokens needed):

1. **Configure on PyPI** (after first release):
   - Go to <https://pypi.org/manage/project/rcommerz-logger-python/settings/publishing/>
   - Add a new publisher:
     - Owner: `rcommerz`
     - Repository: `logger-python`
     - Workflow: `publish.yml`
     - Environment: (leave blank)

2. **Update publish.yml**:
   - Remove the `password` line
   - The workflow will use OIDC trusted publishing automatically

### 3. Enable GitHub Actions

1. Go to your repository on GitHub
2. Navigate to **Settings → Actions → General**
3. Under "Actions permissions", ensure **"Allow all actions and reusable workflows"** is selected
4. Under "Workflow permissions", select **"Read and write permissions"**
5. Check **"Allow GitHub Actions to create and approve pull requests"**
6. Click **"Save"**

### 4. Test the Workflows

#### Test CI (Tests on Push)

```bash
# Make a small change
echo "# Test" >> README.md
git add README.md
git commit -m "test: Trigger CI workflow"
git push
```

Check the **Actions** tab on GitHub to see the test workflow run.

#### Test Publishing (Dry Run)

For the first release, you can test without actually publishing:

1. **Comment out the publish step** in `.github/workflows/publish.yml` temporarily
2. Create and push a test tag:

   ```bash
   git tag v1.0.0-test
   git push origin v1.0.0-test
   ```

3. Check the Actions tab - it should run tests and build
4. Delete the test tag:

   ```bash
   git tag -d v1.0.0-test
   git push origin :refs/tags/v1.0.0-test
   ```

### 5. First Real Release

When ready to publish v1.0.0:

```bash
# Ensure everything is committed and pushed
git status

# Create and push the release tag
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin v1.0.0
```

**What happens automatically:**

1. ✅ GitHub Action triggers on the `v1.0.0` tag
2. ✅ Runs all 69 tests (must pass)
3. ✅ Checks 100% code coverage
4. ✅ Builds the package (wheel + source)
5. ✅ Validates the package with twine
6. ✅ Publishes to PyPI
7. ✅ Creates GitHub release with artifacts
8. ✅ Attaches wheel and source files to the release

### 6. Monitor the Release

1. Go to **Actions** tab on GitHub
2. Click on the running workflow
3. Watch each job execute:
   - Test (runs pytest)
   - Build (creates dist files)
   - Publish to PyPI (uploads to PyPI)
   - Create GitHub Release (creates release)

4. After success, verify:
   - PyPI: <https://pypi.org/project/rcommerz-logger-python/1.0.0/>
   - GitHub Releases: <https://github.com/rcommerz/logger-python/releases>
   - Installation: `pip install rcommerz-logger-python==1.0.0`

## Workflow Details

### Test Workflow (`test.yml`)

**Triggers**: Every push and PR
**Jobs**:

- Tests across Python 3.9, 3.10, 3.11, 3.12
- Code formatting check (Black)
- Linting (flake8)
- Type checking (mypy)
- Security scanning (safety, bandit)

### Publish Workflow (`publish.yml`)

**Triggers**: Tags matching `v*` (e.g., v1.0.0, v1.1.0)
**Jobs**:

1. **Test**: Run full test suite (must pass)
2. **Build**: Create wheel and source distribution
3. **Publish**: Upload to PyPI
4. **Release**: Create GitHub release with artifacts

### Release Drafter (`release-drafter.yml`)

**Triggers**: Every push to main/master
**Purpose**: Automatically drafts release notes based on PRs
**Configuration**: `.github/release-drafter.yml`

### Dependabot (`dependabot.yml`)

**Purpose**: Automatically create PRs for dependency updates
**Schedule**: Weekly
**Updates**: pip dependencies and GitHub Actions versions

## Manual Release Trigger

You can also trigger a release manually without a tag:

1. Go to **Actions** tab on GitHub
2. Select **"Publish to PyPI"** workflow
3. Click **"Run workflow"**
4. Select branch (usually `main`)
5. Click **"Run workflow"**

⚠️ **Note**: Ensure version in `setup.py` is updated before manual trigger!

## Future Releases

For version 1.1.0:

```bash
# 1. Update version in three places:
#    - setup.py (line 8)
#    - pyproject.toml (line 6)
#    - src/__init__.py (line 9)

# 2. Update CHANGELOG.md with new version

# 3. Commit changes
git add setup.py pyproject.toml src/__init__.py CHANGELOG.md
git commit -m "chore: Bump version to 1.1.0"
git push

# 4. Create and push tag
git tag -a v1.1.0 -m "Release version 1.1.0"
git push origin v1.1.0

# 5. GitHub Actions will automatically:
#    - Run tests
#    - Build package
#    - Publish to PyPI
#    - Create GitHub release
```

## Troubleshooting

### Workflow Fails: "Invalid or non-existent authentication"

**Issue**: PyPI token not set or incorrect
**Solution**:

- Verify secret name is exactly `PYPI_API_TOKEN`
- Regenerate token on PyPI
- Update secret in GitHub repository settings

### Workflow Fails: "File already exists"

**Issue**: Version already published to PyPI
**Solution**:

- Increment version number
- You cannot replace existing PyPI versions
- Delete tag, update version, create new tag

### Tests Fail in CI but Pass Locally

**Issue**: Environment differences
**Solution**:

```bash
# Test in clean environment locally
python -m venv test_env
source test_env/bin/activate
pip install -e ".[dev,fastapi]"
pytest
deactivate
rm -rf test_env
```

### Workflow Doesn't Trigger

**Issue**: Tag format incorrect or Actions disabled
**Solution**:

- Ensure tag starts with `v` (e.g., `v1.0.0`)
- Check Actions are enabled in repository settings
- Verify workflow file is in `.github/workflows/`

## Best Practices

1. **Always test before tagging**:

   ```bash
   pytest --cov=rcommerz_logger
   ```

2. **Use semantic versioning**:
   - `v1.0.1` - Bug fixes
   - `v1.1.0` - New features
   - `v2.0.0` - Breaking changes

3. **Review GitHub Actions logs** after each release

4. **Keep secrets secure**:
   - Never commit tokens
   - Rotate tokens periodically
   - Use trusted publishing when available

5. **Test on TestPyPI first** for major releases:
   - Create separate workflow for TestPyPI
   - Test with `-rc1` tags (e.g., `v2.0.0-rc1`)

## Resources

- **GitHub Actions Docs**: <https://docs.github.com/en/actions>
- **PyPI Publishing Action**: <https://github.com/pypa/gh-action-pypi-publish>
- **Trusted Publishing**: <https://docs.pypi.org/trusted-publishers/>
- **Release Drafter**: <https://github.com/release-drafter/release-drafter>

## Support

If you encounter issues with GitHub Actions:

1. Check the Actions tab for error logs
2. Review this guide
3. Open an issue in the repository
4. Contact: <dev@rcommerz.com>
