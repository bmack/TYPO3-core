#!/bin/bash

#########################################################################
# TYPO3 Core Development Project Setup Script
#
# This script creates a new TYPO3 project instance for testing Core
# changes using Composer path repositories and DDEV.
#########################################################################

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Directories
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CORE_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
PROJECTS_DIR="$CORE_ROOT/projects"
TEMPLATES_DIR="$CORE_ROOT/Build/ProjectTemplates"

# Default values
PROJECT_NAME=""
TEMPLATE="standard"
PHP_VERSION="8.2"
DB_VERSION="10.11"

#########################################################################
# Functions
#########################################################################

show_usage() {
    cat << EOF
${BLUE}TYPO3 Core Development Project Setup${NC}

Usage: ./Build/Scripts/createDevProject.sh -n NAME [OPTIONS]

${GREEN}OPTIONS:${NC}
    -n, --name NAME          Project name (required)
    -t, --template TYPE      Template: minimal|standard|full (default: standard)
    -p, --php VERSION        PHP version for DDEV (default: 8.2)
    -d, --db VERSION         MariaDB version for DDEV (default: 10.11)
    -h, --help              Show this help

See Build/Scripts/README.md for examples and detailed documentation.

EOF
}

log_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

log_success() {
    echo -e "${GREEN}✓${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

log_error() {
    echo -e "${RED}✗${NC} $1"
}

validate_template() {
    local template=$1
    if [[ ! -d "$TEMPLATES_DIR/$template" ]]; then
        log_error "Template '$template' not found in $TEMPLATES_DIR"
        log_info "Available templates: minimal, standard, full"
        exit 1
    fi
}

validate_project_name() {
    local name=$1

    # Check if name is empty
    if [[ -z "$name" ]]; then
        log_error "Project name cannot be empty"
        exit 1
    fi

    # Check if name contains only valid characters
    if [[ ! "$name" =~ ^[a-z0-9_-]+$ ]]; then
        log_error "Project name can only contain lowercase letters, numbers, hyphens and underscores"
        exit 1
    fi

    # Check if project already exists
    if [[ -d "$PROJECTS_DIR/$name" ]]; then
        log_error "Project '$name' already exists in $PROJECTS_DIR/$name"
        exit 1
    fi
}

generate_composer_json() {
    local project_dir=$1
    local template=$2

    log_info "Generating composer.json from template '$template'..."

    # Create project directory
    mkdir -p "$project_dir"

    local template_file="$TEMPLATES_DIR/$template/composer.json.template"

    if [[ ! -f "$template_file" ]]; then
        log_error "Template file not found: $template_file"
        exit 1
    fi

    # Copy template file
    cp "$template_file" "$project_dir/composer.json"

    log_success "composer.json generated"
}

generate_ddev_config() {
    local project_dir=$1
    local project_name=$2
    local php_version=$3
    local db_version=$4

    log_info "Generating DDEV configuration..."

    mkdir -p "$project_dir/.ddev"

    cat > "$project_dir/.ddev/config.yaml" << EOF
name: $project_name
type: typo3
docroot: public
php_version: "$php_version"
webserver_type: nginx-fpm
xdebug_enabled: false
database:
  type: mariadb
  version: "$db_version"
use_dns_when_possible: true
composer_version: "2"
web_environment:
  - TYPO3_CONTEXT=Development/Core

# This is a TYPO3 Core development instance
# Changes to typo3/sysext/* are immediately reflected via symlinks
EOF

    log_success "DDEV configuration generated"
}

run_ddev_start() {
    local project_dir=$1

    log_info "Starting DDEV..."
    log_warning "This may take a few minutes on first run..."

    cd "$project_dir"

    if ! command -v ddev &> /dev/null; then
        log_error "DDEV not found in PATH. Please install DDEV first: https://ddev.readthedocs.io/"
        exit 1
    fi

    ddev start

    log_success "DDEV started successfully"

    cd "$CORE_ROOT"
}

show_next_steps() {
    local project_name=$1

    echo ""
    echo -e "${GREEN}Project '$project_name' is ready!${NC}"
    echo ""
    echo -e "${BLUE}Next step:${NC} ddev launch /typo3/install.php"
    echo ""
    echo "See Build/Scripts/README.md for usage and workflow information."
    echo ""
}

#########################################################################
# Parse arguments
#########################################################################

while [[ $# -gt 0 ]]; do
    case $1 in
        -n|--name)
            PROJECT_NAME="$2"
            shift 2
            ;;
        -t|--template)
            TEMPLATE="$2"
            shift 2
            ;;
        -p|--php)
            PHP_VERSION="$2"
            shift 2
            ;;
        -d|--db)
            DB_VERSION="$2"
            shift 2
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            log_error "Unknown option: $1"
            echo ""
            show_usage
            exit 1
            ;;
    esac
done

#########################################################################
# Main execution
#########################################################################

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════════════╗"
echo "║  TYPO3 Core Development - Project Setup                   ║"
echo "╔════════════════════════════════════════════════════════════╗"
echo -e "${NC}"

# Validate inputs
if [[ -z "$PROJECT_NAME" ]]; then
    log_error "Project name is required"
    echo ""
    show_usage
    exit 1
fi

validate_project_name "$PROJECT_NAME"
validate_template "$TEMPLATE"

# Ensure projects directory exists
mkdir -p "$PROJECTS_DIR"

PROJECT_DIR="$PROJECTS_DIR/$PROJECT_NAME"

# Show configuration
log_info "Configuration:"
echo "  Project name:  $PROJECT_NAME"
echo "  Template:      $TEMPLATE"
echo "  Location:      $PROJECT_DIR"
echo "  PHP version:   $PHP_VERSION"
echo "  DB version:    $DB_VERSION"
echo ""

# Create project
generate_composer_json "$PROJECT_DIR" "$TEMPLATE"
generate_ddev_config "$PROJECT_DIR" "$PROJECT_NAME" "$PHP_VERSION" "$DB_VERSION"
run_ddev_start "$PROJECT_DIR"

# Update .gitignore in Core root if needed
if ! grep -q "^/projects/" "$CORE_ROOT/.gitignore" 2>/dev/null; then
    log_info "Adding /projects/ to .gitignore..."
    echo -e "\n# TYPO3 Core development project instances\n/projects/" >> "$CORE_ROOT/.gitignore"
    log_success "Updated .gitignore"
fi

show_next_steps "$PROJECT_NAME"

exit 0
