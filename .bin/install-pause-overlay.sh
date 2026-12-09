#!/usr/bin/env bash
SELECTED_SYSTEM=$1
THEME_NAME="arc-stones"
PAUSE_OVERLAY_PATH="./assets/pause"
SELECTED_PAUSE_OVERLAY="$PAUSE_OVERLAY_PATH/$SELECTED_SYSTEM"
SUPPORTED_PAUSE_OVERLAYS="$(ls -1 $PAUSE_OVERLAY_PATH)"

# The RetroArch config is the first one that exists of the Rocknix and the
# per-user locations. Set RETROARCH_CONFIG_FILE to use a different file.
if [[ -z $RETROARCH_CONFIG_FILE ]]; then
    RETROARCH_CONFIG_FILE="/storage/.config/retroarch/retroarch.cfg"
    for candidate in "/storage/.config/retroarch/retroarch.cfg" "$HOME/.config/retroarch/retroarch.cfg"; do
        if [[ -f "$candidate" ]]; then
            RETROARCH_CONFIG_FILE="$candidate"
            break
        fi
    done
fi
PAUSE_OVERLAY_INSTALL_PATH="$(dirname "$RETROARCH_CONFIG_FILE")/overlays/pause"

if [[ $SELECTED_SYSTEM == "" ]]; then
    echo "Please specify your desired Pause Overlay"
    echo "List of available Pause Overlays:"
    echo ""
    echo "all (install all overlays below)"
    echo "$(ls -1 $PAUSE_OVERLAY_PATH)"
    echo ""
    echo "Sample usage:"
    echo " $0 generic"
    echo ""
    echo "Edits $RETROARCH_CONFIG_FILE (override with RETROARCH_CONFIG_FILE=<path>)."
    echo "With all, every overlay is installed and the last one installed is the active overlay."
    exit
fi

if ! [[ -f "$RETROARCH_CONFIG_FILE" ]]; then
    echo "ERROR: RetroArch config $RETROARCH_CONFIG_FILE does not exist" >&2
    exit 1
fi

# Back up the config once per run, before the first edit.
cp "$RETROARCH_CONFIG_FILE" "${RETROARCH_CONFIG_FILE}.bak"

# ==============================================================================
# Global Functions
# ==============================================================================

install_pause_overlay () {
    overlay=$1
    echo "----------------------------"
    echo "Installing $overlay"
    echo "Targeting $RETROARCH_CONFIG_FILE"
    echo "Using $overlay/$THEME_NAME-$overlay-pause-overlay.cfg"

    SELECTED_PAUSE_OVERLAY="$PAUSE_OVERLAY_PATH/$overlay"
    if ! [[ -f "${SELECTED_PAUSE_OVERLAY}/$THEME_NAME-$overlay-pause-overlay.cfg" ]]; then
        echo "ERROR: $overlay is not a valid Pause Overlay selection"
        echo "List of available Pause Overlays:"
        echo "$(ls -1 $PAUSE_OVERLAY_PATH)"
        exit
    fi

    echo "Installing to $PAUSE_OVERLAY_INSTALL_PATH"

    if ! [[ -f "$PAUSE_OVERLAY_INSTALL_PATH" ]]; then
        mkdir -p "$PAUSE_OVERLAY_INSTALL_PATH"
    fi

    cp -r "$SELECTED_PAUSE_OVERLAY" "$PAUSE_OVERLAY_INSTALL_PATH/"

    echo "Copied $SELECTED_PAUSE_OVERLAY to $PAUSE_OVERLAY_INSTALL_PATH"

    # --------------------------------------------------------------------------
    # Modify retroarch.cfg to use the pause overlay
    # --------------------------------------------------------------------------
    ACTIVE_PAUSE_OVERLAY_FILE="$PAUSE_OVERLAY_INSTALL_PATH/$overlay/$THEME_NAME-$overlay-pause-overlay.cfg"
    echo "Replacing values in $RETROARCH_CONFIG_FILE"
    echo "input_overlay_enable = true"
    sed -i "/input_overlay_enable/s/=.*/= true/" "$RETROARCH_CONFIG_FILE"

    echo "input_overlay = \"$ACTIVE_PAUSE_OVERLAY_FILE\""
    sed -i "/^# input_overlay /s|# input_overlay =|input_overlay =|" "$RETROARCH_CONFIG_FILE"
    sed -i "/^input_overlay /s|=.*|= \"$ACTIVE_PAUSE_OVERLAY_FILE\"|" "$RETROARCH_CONFIG_FILE"

    echo ""
    echo "----------------------------"
    echo "Don't forget you still have to update the retroarch.cfg file to use your preferred pause button. Pause and Overlay need to be set the same button."
    echo "These are the values that need to be updated:"
    echo ""
    echo "input_pause_toggle = \"p\"  # keyboard \"P\""
    echo "input_overlay_next = \"p\"  # same as the pause toggle key"
    echo ""
    echo "input_pause_toggle_btn = \"10\" # specify your pause button, 10 might not be the correct value for your controller"
    echo "input_overlay_next_btn = \"10\" # specify your button to trigger overlay. Need to be the same value as input_pause_toggle_btn"
    echo "----------------------------"
    echo ""
    echo "DONE"
}

# ==============================================================================
# Install All Pause Overlays
# ==============================================================================

if [[ $SELECTED_SYSTEM == "all" ]]; then
    echo "Installing all Pause Overlays"

    for overlay in $SUPPORTED_PAUSE_OVERLAYS; do
        install_pause_overlay $overlay
    done

    exit
fi

# ==============================================================================
# Install Specific Pause Overlays
# ==============================================================================

install_pause_overlay $SELECTED_SYSTEM
