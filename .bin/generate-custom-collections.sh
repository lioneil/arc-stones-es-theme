#!/usr/bin/env bash
# TODO: add more games
# format:
# [custom-collection]:"game1;game2;case-insensitive;supports spaces;etc"
typeset -A GAMES=(
    [artoffighting]="aof;art of fighting;the art of fighting"
    [asterix]="asterix;obelix"
    [contra]="contra;super contra;scontra;probotector"
    [darkstalkers]="darkstalkers;dstlk;vhunt;vsav"
    [earthwormjim]="earthwormjim;earthworm jim"
    [fatalfury]="fatalfury;fatal fury;rbff;fatfur;garou"
    [finalfight]="finalfight;final fight;ffight"
    [jojo]="jojo;jojoba"
    [kof]="kof;king of fighter;the king of fighter"
    [marvelvscapcom]="mvsc;marvelvscapcom;mshvsfa;msh;xmcota;xmvsf;Marvel vs. Capcom;Marvel Superheroes vs.;X-Men vs."
    [megamanx]="megamanx;megaman x;mega man x;SLUS-00561;SLUS-01334;SLUS-01395"
    [metalslug]="metalslug;Metal Slug;mslug"
    [metroid]="metroid;Super Metroid"
    [pokemon]="pokemon;pokémon"
    [powerinstinct]="powerinstinct;powerins;pwrinst;groovef;Power Instinct"
    [romhacks]="romhacks;sfiii3an;sfz3mix;Clock Tower Deluxe"
    [samuraishodown]="samuraishodown;samurai shodown;samsho;samsh5"
    # careful not to add just "sonic",
    # because it will pickup "Sonic Wings", and other non-hedgehog games
    [sonic]="sonic the hedgehog;sonic and knuckles;sonic & knuckles"
    [streetfighter]="sf1;sf2;sfii;street fighter;hsf;ssf;sfa;sfz"
    [streetsofrage]="streetsofrage;streets of rage;bare knuckle;mt_srage;mp_sor"
    [supermario]="super mario"
    [tmnt]="tmnt;teenage mutant ninja turtles;"
    [zelda]="zelda;the legend of zelda;legend of zelda;tloz;link's awakening"
)

# Matching is case-insensitive (nocasematch is set below).
VALID_EXTENSIONS="nes|fds|sfc|smc|gb|gbc|gba|nds|md|gen|bin|smd|sms|gg|32x|pce|sgx|ngp|ngc|ws|wsc|a26|a78|lnx|n64|z64|v64|pbp|cso|iso|chd|cue|gdi|cdi|m3u|rvz|zip|7z|rar"

COLLECTIONS="$(ls -1 ./)"
COLLECTIONS="${COLLECTIONS}"

# Path defaults are auto-detected per platform (RetroPie, Rocknix, etc.).
# The user is prompted to confirm or override before the script runs.
detect_path() {
    for candidate in "$@"; do
        if [[ -d "$candidate" ]]; then
            echo "$candidate"
            return
        fi
    done
    echo "$1"
}

prompt_path() {
    local label="$1" default="$2" input
    read -r -p "$label [$default]: " input </dev/tty
    echo "${input:-$default}"
}

# Succeeds when a file only belongs to a bigger game in its folder: a .bin track
# that a .cue (same base name, or any .cue naming it) describes, or a .cue/.chd
# disc that an .m3u lists. Cartridge .bin files with no .cue are not disc parts.
is_disc_part() {
    local dir="$1" file="$2" other
    if [[ $file == *.bin ]]; then
        [[ -f "$dir/${file%.*}.cue" ]] && return 0
        for other in "$dir"/*.cue; do
            [[ -f $other ]] && grep -qiF -- "$file" "$other" && return 0
        done
    elif [[ $file == *.cue || $file == *.chd ]]; then
        for other in "$dir"/*.m3u; do
            [[ -f $other ]] && grep -qiF -- "$file" "$other" && return 0
        done
    fi
    return 1
}

DEFAULT_ROMS_PATH="$(detect_path "/roms" "/storage/roms" "$HOME/RetroPie/roms")"
DEFAULT_COLLECTIONS_PATH="$(detect_path "/storage/.config/emulationstation/collections" "$HOME/.emulationstation/collections")"

shopt -s nocasematch

force_delete=false
list_only=false
collection_name=false
while getopts ':fln:' OPTION; do
    case "$OPTION" in
        f) echo "FORCE DELETE: on"
            force_delete=true ;;
        l) echo "List supported custom collections"
            rm "./SUPPORTED_CUSTOM_COLLECTIONS.txt"
            list_only=true ;;
        n)
            collection_name=$OPTARG ;;
        ?) echo "Script usage: .bin/$(basename $0) -[f][l][n <name>]" >&2
            exit 1 ;;
    esac
done

if ! [[ $collection_name == false ]]; then
    if ! [[ -v $GAMES[$collection_name] ]]; then
        echo "Found: $collection_name"
        collection_games="${GAMES[$collection_name]}"
        GAMES=(["$collection_name"]="$collection_games")
    fi
fi

# Prompt for paths (skipped in list-only mode since it doesn't touch ROMs/collections)
if ! $list_only; then
    ROMS_PATH="$(prompt_path "ROMs path" "$DEFAULT_ROMS_PATH")"
    ES_COLLECTIONS_PATH="$(prompt_path "EmulationStation collections path" "$DEFAULT_COLLECTIONS_PATH")"

    if [[ ! -d "$ROMS_PATH" ]]; then
        echo "Error: ROMs path '$ROMS_PATH' does not exist." >&2
        exit 1
    fi
    if [[ ! -d "$ES_COLLECTIONS_PATH" ]]; then
        echo "Error: collections path '$ES_COLLECTIONS_PATH' does not exist." >&2
        exit 1
    fi

    INSTALLED_SYSTEMS="$(ls -1 "$ROMS_PATH")"
    INSTALLED_SYSTEMS="${INSTALLED_SYSTEMS/all/}"
fi

for collection in "${!GAMES[@]}"; do
    IFS=';'
    filenames="${GAMES[$collection]}"
    filenames=($filenames)
    unset IFS
    collected=()
    name="custom-${collection}.cfg"

    if $list_only; then
        echo "$collection"
        collected+=($collection)
        printf "%s\n" "${collection}" >> "./SUPPORTED_CUSTOM_COLLECTIONS.txt"
        continue
    fi

    if $force_delete; then
        if [[ -f "${ES_COLLECTIONS_PATH}/${name}" ]]; then
            echo "Deleting file $name"
            rm -r "${ES_COLLECTIONS_PATH}/${name}"
        fi
    fi

    echo "Scanning collection: $collection"

    if [[ -f "${ES_COLLECTIONS_PATH}/${name}" ]]; then
        echo "SKIPPING $collection: Custom collection $name already exists."
        echo "-----------------"
        continue
    fi

    for filename in "${filenames[@]}"; do
        IFS=$'\n'
        filename="${filename}"

        for system in $INSTALLED_SYSTEMS; do
            if ! [[ -d $ROMS_PATH/${system} ]]; then
                continue
            fi

            results="$(ls -1 $ROMS_PATH/${system})"

            for file in $results; do
                if [[ $file = $filename* ]]; then
                    if ! [[ $file =~ .*\.($VALID_EXTENSIONS)$ ]]; then
                        echo "✘ SKIPPING: Unknown file extension for $file";
                        continue
                    fi

                    if is_disc_part "$ROMS_PATH/${system}" "$file"; then
                        echo "✘ SKIPPING: $file is part of a disc image or playlist"
                        continue
                    fi

                    echo "✓ FOUND MATCH: [$system] $ROMS_PATH/${system}/$file"
                    file=$ROMS_PATH/${system}/$file

                    if ! [[ -f $file ]]; then
                        continue
                    fi

                    collected+=($file)
                fi
            done
        done
        unset IFS
    done


    if ! [ -z "$collected" ]; then
        echo "Adding entries to $ES_COLLECTIONS_PATH/$name"
        printf "%s\n" "${collected[@]}" > "$ES_COLLECTIONS_PATH/$name"
    else
        echo "No games collected for $collection"
    fi
    echo "-----------------"
done

echo "
Done."
