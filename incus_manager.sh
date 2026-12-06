
#!/usr/bin/env bash

set -o nounset

REMOTE="images"
PROFILE="default"

# -------------------------
# Utilities
# -------------------------

exists() {
    incus info "$1" >/dev/null 2>&1
}

require_name() {
    if [[ -z "${2:-}" ]]; then
        echo "Error: instance name required."
        exit 1
    fi
}

# -------------------------
# Instance management
# -------------------------

launch() {
    local image="$1"
    local name="${2:-${image##*/}}"

    if exists "$name"; then
        echo "Instance already exists: $name"
        return 1
    fi

    echo "Launching $name using $image..."
    incus launch "$image" "$name"
    
    echo "Launching image..."
    if incus launch "$image" "$name"; then
     incus shell "$name"
    else 
     echo "Failed to launch $name"
     return 1 
    fi

}

start() {
    exists "$1" || {
        echo "Instance not found: $1"
        return 1
    }

    incus start "$1"
}

stop() {
    exists "$1" || {
        echo "Instance not found: $1"
        return 1
    }

    incus stop "$1"
}

restart() {
    exists "$1" || return 1
    incus restart "$1"
}

delete() {
    exists "$1" || return 1

    read -r -p "Delete $1? [y/N]: " answer

    [[ "$answer" == "y" ]] &&
        incus delete "$1"
}

enter() {
    exists "$1" || return 1
    incus exec "$1" -- bash
}

# -------------------------
# Bulk operations
# -------------------------

stop_all() {
    incus list -c n --format csv |
    while IFS= read -r name; do
        [[ -n "$name" ]] && incus stop "$name"
    done
}

start_all() {
    incus list -c n --format csv |
    while IFS= read -r name; do
        [[ -n "$name" ]] && incus start "$name"
    done
}

delete_all() {
    read -r -p "Delete ALL instances? [y/N]: " answer

    [[ "$answer" == "y" ]] || return 0

    incus list -c n --format csv |
    while IFS= read -r name; do
        [[ -n "$name" ]] && incus delete "$name"
    done
}

# -------------------------
# Information
# -------------------------

list() {
    incus list
}

images() {
    incus image list "$REMOTE:"
}

status() {
    incus info
}

help() {
    cat <<EOF
Incus Manager

Usage: ./incus-manager.sh OPTION [ARGUMENT]

--launch IMAGE [NAME]
--start NAME
--stop NAME
--restart NAME
--delete NAME
--enter NAME

--start-all
--stop-all
--delete-all

--list
--images
--status
--help
EOF
}

# -------------------------
# CLI
# -------------------------

case "${1:-}" in
    --launch)
        require_name "$@"
        launch "$2" "${3:-}"
        ;;

    --start)
        require_name "$@"
        start "$2"
        ;;

    --stop)
        require_name "$@"
        stop "$2"
        ;;

    --restart)
        require_name "$@"
        restart "$2"
        ;;

    --delete)
        require_name "$@"
        delete "$2"
        ;;

    --enter)
        require_name "$@"
        enter "$2"
        ;;

    --start-all) start_all ;;
    --stop-all) stop_all ;;
    --delete-all) delete_all ;;

    --list) list ;;
    --images) images ;;
    --status) status ;;
    --help|-h) help ;;

    *)
        echo "Unknown option. Use --help."
        exit 1
        ;;
esac
