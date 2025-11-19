# TYPO3 Core Development - Project Templates

This directory contains templates for creating TYPO3 development project instances that link to the Core repository via Composer path repositories.

The createDevProject.sh script simplifies TYPO3 Core development by creating composer-based project instances that link directly to your local Core repository via symlinks.

## Quick Start

```bash
# Create a standard project - everything is automated
./Build/Scripts/createDevProject.sh -n my-site

# After setup completes, visit the install wizard
ddev launch /typo3/install.php
```

## What It Does

The `createDevProject.sh` script:
1. Creates `composer.json` with path repositories to `typo3/sysext/*`
2. Creates DDEV configuration (`.ddev/config.yaml`)
3. Runs `ddev start` which automatically:
    - Installs dependencies via composer
    - Creates directory structure (public/, var/, config/)
    - Sets up symlinks to your Core system extensions

**Result:** Any changes you make to files in `typo3/sysext/*` are immediately reflected in your project instance—no reinstallation required.

## Examples

```bash
# Create a standard project
./Build/Scripts/createDevProject.sh -n my-site

# Create a minimal project (only essential extensions)
./Build/Scripts/createDevProject.sh -n test -t minimal

# Create a full project with all system extensions and PHP 8.3
./Build/Scripts/createDevProject.sh -n feature-test -t full -p 8.3

# Create project with specific database version
./Build/Scripts/createDevProject.sh -n db-test -d 11.4
```

## Options

```
-n, --name NAME          Project name (required)
-t, --template TYPE      Template: minimal|standard|full (default: standard)
-p, --php VERSION        PHP version for DDEV (default: 8.2)
-d, --db VERSION         MariaDB version for DDEV (default: 10.11)
-h, --help              Show this help
```

## Available Templates

### minimal
Contains only the essential system extensions needed for a basic TYPO3 installation:
- core, backend, frontend, extbase, fluid, install

**Use case**: Lightweight testing, focused Core development

### standard (default)
Includes commonly used system extensions for a typical TYPO3 installation:
- All from minimal, plus: adminpanel, belog, beuser, dashboard, extensionmanager, felogin, filelist, fluid-styled-content, form, impexp, info, lowlevel, opendocs, recordlist, recycler, redirects, reports, rte-ckeditor, scheduler, seo, setup, sys-note, tstemplate, viewpage

**Use case**: General development and testing

### full
All available system extensions from the Core repository:
- Everything from standard, plus: filemetadata, indexed-search, linkvalidator, reactions, styleguide, webhooks, workspaces

**Use case**: Comprehensive testing, extension compatibility testing

## Development Workflow

1. **Create a project** using the setup script (automatically starts DDEV)
   ```bash
   ./Build/Scripts/createDevProject.sh -n my-site
   ```

2. **Complete TYPO3 installation** by visiting the provided URL
   ```bash
   ddev launch /typo3/install.php
   ```

3. **Make changes** in `typo3/sysext/*` (Core repository)

4. **Changes are instant** via symlinks - no reinstall needed

5. **Test** your changes in the project

6. **Flush caches** if needed:
   ```bash
   ddev typo3 cache:flush
   ```

7. **Commit** your Core changes when satisfied

## Project Structure

When you create a project, the script generates:
- `composer.json` with path repositories
- `.ddev/config.yaml` for DDEV configuration

After running `ddev start`, DDEV and Composer automatically create:

```
projects/my-site/
├── .ddev/
│   └── config.yaml          # DDEV configuration
├── composer.json            # Generated from template
├── config/                  # Auto-created by TYPO3
│   └── sites/
├── public/                  # Auto-created by Composer
│   ├── fileadmin/
│   ├── typo3/              # Symlinked from vendor
│   ├── typo3conf/ext/
│   └── uploads/
├── vendor/
│   └── typo3/cms-*/        # Symlinked to ../../typo3/sysext/*
└── var/                     # Auto-created by TYPO3
```

## Useful Commands

```bash
# Navigate to project
cd projects/my-site

# Launch TYPO3 install wizard
ddev launch /typo3/install.php

# Launch TYPO3 backend
ddev launch /typo3

# Flush caches
ddev typo3 cache:flush

# Add third-party extensions
ddev composer require vendor/extension

# SSH into container
ddev ssh

# View logs
ddev logs

# Stop project
ddev stop

# Delete project
ddev delete
```

## Running Multiple Projects

You can run multiple projects simultaneously:

```bash
# Create and start first project
./Build/Scripts/createDevProject.sh -n project-a

# Create and start second project
./Build/Scripts/createDevProject.sh -n project-b

# Both projects run with unique ports automatically assigned by DDEV
# Check with: ddev list
```

## Adding Third-Party Extensions

Once a project is created, you can add external extensions:

```bash
cd projects/my-site
ddev composer require vendor/extension
```

The project's `composer.json` supports both local (path) and remote (Packagist) repositories.

## Troubleshooting

### DDEV won't start
- Ensure DDEV is installed: https://ddev.readthedocs.io/
- Check Docker is running
- Check for port conflicts with `ddev list`

### Composer can't find packages
- Ensure you're using `@dev` constraint for local packages
- Check that path `../../typo3/sysext/*` resolves correctly
- Run `ddev composer update` to refresh path repositories

### Symlinks not working
- Verify `"symlink": true` is in composer.json options
- Check filesystem supports symlinks (Windows: requires admin or developer mode)
- On Windows, you may need to enable Developer Mode in Settings

### DDEV port conflicts
- Each project gets a unique name, DDEV auto-assigns ports
- Check with `ddev list` to see all running projects
- Stop unused projects with `ddev stop -a`

### Changes not reflected
- Symlinks work immediately for PHP code
- Clear TYPO3 caches: `ddev typo3 cache:flush`
- For template/JavaScript changes, you may need to rebuild frontend assets

### Project already exists error
- Choose a different project name
- Or remove the existing project:
  ```bash
  cd projects/old-project
  ddev delete -O
  cd ../..
  rm -rf projects/old-project
  ```

