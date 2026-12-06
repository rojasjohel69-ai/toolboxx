#!/bin/bash
set -euo pipefail

readonly HOME_DIR="${HOME:?HOME is not set}"

show_help() {
    cat <<'EOF'
Usage:
  auxiliar.sh                 Set the configured Hyprland wallpaper
  auxiliar.sh --organize      Preview file moves from the home directory
  auxiliar.sh --organize --apply
                               Move supported files into category folders
  auxiliar.sh --help           Show this help

The organizer only checks regular, non-hidden files directly inside ~/.
It leaves folders, hidden files, unknown file types, and auxiliar.sh alone.
EOF
}

category_for() {
    local extension="$1"

    case "$extension" in
        txt|md|pdf|doc|docx|odt|rtf|csv|tsv|xls|xlsx|ppt|pptx|odp|epub)
            printf '%s\n' "Documents"
            ;;
        png|jpg|jpeg|gif|webp|bmp|svg|tif|tiff|heic|avif)
            printf '%s\n' "Pictures"
            ;;
        mp4|mkv|mov|avi|webm|mpeg|mpg|m4v)
            printf '%s\n' "Videos"
            ;;
        mp3|flac|wav|ogg|opus|m4a|aac|wma)
            printf '%s\n' "Music"
            ;;
        zip|7z|rar|tar|gz|bz2|xz|zst|tgz|lz4)
            printf '%s\n' "Archives"
            ;;
        py|pyw)
            printf '%s\n' "Scripts/Python"
            ;;
        sh)
            printf '%s\n' "Scripts/BASH"
            ;;
        *)
            return 1
            ;;
    esac
}

organize_home() {
    local apply=false
    if [[ "${1:-}" == "--apply" ]]; then
        apply=true
    elif [[ -n "${1:-}" ]]; then
        printf 'Unknown organizer option: %s\n' "$1" >&2
        show_help >&2
        return 2
    fi

    local source_file base extension category destination_dir destination stem suffix index
    local count=0

    shopt -s nullglob
    for source_file in "$HOME_DIR"/*; do
        [[ -f "$source_file" && ! -L "$source_file" ]] || continue

        base="${source_file##*/}"
        [[ "$base" != "auxiliar.sh" ]] || continue
        [[ "$base" != auxiliar.sh.tmp.* ]] || continue
        [[ "$base" == *.* ]] || continue

        extension="${base##*.}"
        extension="${extension,,}"
        category="$(category_for "$extension")" || continue
        destination_dir="$HOME_DIR/$category"
        destination="$destination_dir/$base"

        if [[ -e "$destination" || -L "$destination" ]]; then
            stem="${base%.*}"
            suffix=".${base##*.}"
            index=1
            while [[ -e "$destination_dir/${stem} (${index})${suffix}" || -L "$destination_dir/${stem} (${index})${suffix}" ]]; do
                ((index += 1))
            done
            destination="$destination_dir/${stem} (${index})${suffix}"
        fi

        if [[ "$apply" == true ]]; then
            mkdir -p -- "$destination_dir"
            mv -- "$source_file" "$destination"
            printf 'Moved: %s -> %s\n' "$base" "${destination#"$HOME_DIR"/}"
        else
            printf 'Would move: %s -> %s\n' "$base" "${destination#"$HOME_DIR"/}"
        fi
        ((count += 1))
    done

    if [[ "$apply" == true ]]; then
        printf 'Finished. %d file(s) organized.\n' "$count"
    elif (( count == 0 )); then
        printf 'No supported files found in ~/ to organize.\n'
    else
        printf 'Preview only. Run with --organize --apply to move these files.\n'
    fi
}

case "${1:-}" in
    --help|-h)
        show_help
        ;;
    --organize)
        shift
        organize_home "${1:-}"
        ;;
    "")
        source "/tmp/hypr/${USER:-}/.Hyprland/Hyprland/.env" 2>/dev/null || true
        hyprctl hyprpaper wallpaper "$HOME_DIR/Downloads/wallpaper3.jpg"
        ;;
    *)
        printf 'Unknown option: %s\n' "$1" >&2
        show_help >&2
        exit 2
        ;;
esac
