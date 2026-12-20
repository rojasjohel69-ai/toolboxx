#!/bin/bash
#
# gen_hash.sh – generate a random hash from a random password
# drawn from any wordlist in /usr/share/seclists/Passwords/Common-Credentials.
#
# Features
# --------
# * Picks a random wordlist file from the whole Common‑Credentials folder
# * Picks a random line (password/user) from that file
# * Chooses a random OpenSSL digest algorithm (MD4 … SHAKE128/256)
# * With 50 % probability applies a simple “rule”:
#       – 50 % chance: capitalize the first letter
#       – 50 % chance: append a random digit (0‑9)
# * Writes the hash (line 1) and the clear‑text password (line 2) to a .txt file
# * Prints only the filename and the password on screen (the hash stays hidden)
#

# -------------------------------------------------
# 1️⃣  Algorithms supported by `openssl dgst`
# -------------------------------------------------
ALL_ALGO=(
    "md4" "md5" "sha1" "sha224" "sha256" "sha384" "sha512"
    "sha3-256" "sha3-384" "sha3-512"
    "shake128" "shake256"
)

# -------------------------------------------------
# 2️⃣  Pick a random algorithm
# -------------------------------------------------
ALGO="${ALL_ALGO[$(( RANDOM % ${#ALL_ALGO[@]} ))]}"

# -------------------------------------------------
# 3️⃣  Pick a random wordlist from the seclists folder
# -------------------------------------------------
WORDLIST_DIR="/usr/share/seclists/Passwords/Common-Credentials"
shopt -s nullglob
files=( "$WORDLIST_DIR"/* )
shopt -u nullglob

if [[ ${#files[@]} -eq 0 ]]; then
    echo "No wordlists found in $WORDLIST_DIR" >&2
    exit 1
fi

rfile="${files[$(( RANDOM % ${#files[@]} ))]}"

# -------------------------------------------------
# 4️⃣  Pick a random line from that wordlist
# -------------------------------------------------
rpassword=$(shuf -n 1 "$rfile")

# -------------------------------------------------
# 5️⃣  Randomly apply a “rule” (50 % chance)
# -------------------------------------------------
if (( RANDOM % 2 )); then
    # rule: either capitalize first letter or append a digit
    if (( RANDOM % 2 )); then
        # capitalize first character
        [[ "${rpassword,,}" =~ ^([a-z])(.*)$ ]] && \
            rpassword="${BASH_REMATCH[1]^^}${BASH_REMATCH[2]}"
    else
        # append a random digit 0‑9
        rpassword="${rpassword}$(( RANDOM % 10 ))"
    fi
fi

# -------------------------------------------------
# 6️⃣  Hash the password with the chosen OpenSSL algorithm
# -------------------------------------------------
hash_openssl() {
    local algo="$1"
    printf '%s' "$rpassword" |
        openssl dgst -"$algo" 2>/dev/null |
        awk -F= '{print $2}' |
        tr -d '[:space:]'
}
HASH=$(hash_openssl "$ALGO")

# Fallback: if for some reason the hash is empty (e.g. SHAKE without length),
# use sha256 instead.
if [[ -z "$HASH" ]]; then
    ALGO="sha256"
    HASH=$(hash_openssl "$ALGO")
fi

# -------------------------------------------------
# 7️⃣  Output filename – use a sanitized version of the password
# -------------------------------------------------
OUTPUT_FILE="$(printf '%s' "$rpassword" | tr -cd 'a-zA-Z0-9').txt"
if [[ -z "$OUTPUT_FILE" ]]; then
    OUTPUT_FILE="hash.txt"
fi

# -------------------------------------------------
# 8️⃣  Write hash (line 1) + clear‑text password (line 2) to file
# -------------------------------------------------
{
    printf '%s\n' "$HASH"
    printf '%s\n' "$rpassword"
} > "$OUTPUT_FILE"

# -------------------------------------------------
# 9️⃣  Status message (no hash displayed)
# -------------------------------------------------
echo "Generated hash file: $OUTPUT_FILE"
echo "Password: $rpassword"