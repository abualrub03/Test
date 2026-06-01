#!/bin/bash
# =========================================================================
# SYSTEM COMPONENT: Multimodal Terminal Engine
# =========================================================================

# --- 1. System Configurations & Security Parameters ---
ENDPOINT_KEY="AIzaSyDwhnz61rriltvz0qrnhFU8Xz5r65sg0P800"
# UPDATED: Verified 2026 API Endpoints
TARGET_MODEL="gemini-3.5-flash"
API_URL="https://generativelanguage.googleapis.com/v1beta/models/${TARGET_MODEL}:generateContent?key=${ENDPOINT_KEY}"

DEFAULT_SESSION="default"
CURRENT_SESSION="$DEFAULT_SESSION"
HISTORY_FILE="session_${CURRENT_SESSION}.json"
STAGING_FILE="staging_${CURRENT_SESSION}.json"
TEMP_FILE="temp_${CURRENT_SESSION}.json"

# --- 2. Security & Stability: Global Trap for Clean Exit ---
trap 'rm -f staging_*.json temp_*.json; echo -e "\nSystem terminated. Cleanup complete."; exit 0' INT TERM

# --- 3. Operational Dependency Auditing ---
verify_dependencies() {
    for cmd in curl jq file base64; do
        if ! command -v "$cmd" &> /dev/null; then
            echo "Critical System Exception: Required package dependency '$cmd' is missing."
            echo "Remediation Script: Run 'sudo yum install epel-release file coreutils -y && sudo yum install curl jq -y'"
            exit 1
        fi
    done
}

# --- 4. Local State Structuring ---
init_session_files() {
    HISTORY_FILE="session_${CURRENT_SESSION}.json"
    STAGING_FILE="staging_${CURRENT_SESSION}.json"
    TEMP_FILE="temp_${CURRENT_SESSION}.json"
    
    if [ ! -f "$HISTORY_FILE" ] || [ ! -s "$HISTORY_FILE" ]; then
        echo '{"contents": []}' > "$HISTORY_FILE"
    fi
    echo '[]' > "$STAGING_FILE"
}

# --- 5. Subroutine System Commands ---
display_help_menu() {
    echo "------------------------------------------------------------------------"
    echo "  AVAILABLE OPERATIONAL SYSTEM COMMANDS:"
    echo "  \help             - View the operational documentation and systems overview."
    echo "  \list             - List all localized session tracking database files."
    echo "  \session <name>   - Switch to a different workspace context target."
    echo "  \image <path>...  - Attach one or multiple images (space-separated paths)."
    echo "  \model <name>     - Hot-swap the active engine (e.g., \model pro or \model flash)."
    echo "  \clear            - Purge tracking metrics and reset active context window."
    echo "  END               - Submit all text/images entered above to the remote server."
    echo "  exit              - Cleanly terminate the execution thread."
    echo ""
    echo "  USAGE GUIDELINES & SYSTEM LIMITS:"
    echo "  - Token Limits: The active model supports up to 1,000,000 to 2,000,000 tokens."
    echo "  - Image Limits: Keep to 10-20 images per request to prevent network timeouts."
    echo "    Base64 encoding increases file payload size significantly."
    echo "  - Image Paths: Use absolute paths (e.g., /home/user/syslog.png)."
    echo "    Ensure your file paths do NOT contain spaces."
    echo "    Use the 'realpath <filename>' command in another terminal to find exact paths."
    echo "------------------------------------------------------------------------"
}

list_active_sessions() {
    echo "--- Active Locally Stored Workspaces ---"
    local files=(session_*.json)
    if [ -e "${files[0]}" ]; then
        for f in "${files[@]}"; do
            local s_name=$(echo "$f" | sed 's/^session_//;s/\.json$//')
            if [ "$s_name" == "$CURRENT_SESSION" ]; then
                echo "  * ${s_name} (ACTIVE WORKSPACE)"
            else
                echo "    ${s_name}"
            fi
        done
    else
        echo "  No active workspace tracking files detected."
    fi
    echo "----------------------------------------"
}

# Execute Environment Guard Rails
verify_dependencies
init_session_files

clear
echo "========================================================================="
echo "  Multimodal Terminal Interface                          "
echo "  Active Model: $TARGET_MODEL                  "
echo "========================================================================="
display_help_menu

# --- 6. Main Runtime Logic Loop ---
while true; do
    echo ""
    echo "[WORKSPACE: $CURRENT_SESSION | MODEL: $TARGET_MODEL] Input (Type 'END' to execute or '\help'):"
    USER_INPUT=""
    FIRST_LINE=true
    
    # Buffered Multi-line Input Capture Engine
    while IFS= read -r line; do
        # Evaluate localized macro calls
        if [ "$FIRST_LINE" = true ]; then
            FIRST_LINE=false
            
            if [[ "$line" == "\\help" ]]; then
                display_help_menu
                continue 2
            elif [[ "$line" == "\\list" ]]; then
                list_active_sessions
                continue 2
            elif [[ "$line" == "\\clear" ]]; then
                echo '{"contents": []}' > "$HISTORY_FILE"
                echo '[]' > "$STAGING_FILE"
                echo "System: Active memory tracking for session '$CURRENT_SESSION' has been purged."
                continue 2
            elif [[ "$line" == "\\session"* ]]; then
                NEW_SESS=$(echo "$line" | awk '{print $2}')
                if [ -z "$NEW_SESS" ]; then
                    echo "System Error: Missing workspace target token name. Usage: \session <name>"
                else
                    CURRENT_SESSION="$NEW_SESS"
                    init_session_files
                    echo "System: Context switched to target workspace profile: '$CURRENT_SESSION'"
                fi
                continue 2
            elif [[ "$line" == "\\model"* ]]; then
                NEW_MODEL=$(echo "$line" | awk '{print $2}')
                if [ -z "$NEW_MODEL" ]; then
                    echo "System Error: Missing model identifier. Usage: \model <flash|pro>"
                else
                    # FIXED: Mapped to verified models from your server's curl output
                    if [[ "$NEW_MODEL" == "flash" ]]; then
                        TARGET_MODEL="gemini-3.5-flash"
                    elif [[ "$NEW_MODEL" == "pro" ]]; then
                        TARGET_MODEL="gemini-3.1-pro-preview"
                    else
                        TARGET_MODEL="$NEW_MODEL"
                    fi
                    # Reconstruct API URL with new model
                    API_URL="https://generativelanguage.googleapis.com/v1beta/models/${TARGET_MODEL}:generateContent?key=${ENDPOINT_KEY}"
                    echo "System: Engine architecture hot-swapped to '$TARGET_MODEL'."
                fi
                continue 2
            elif [[ "$line" == "\\image"* ]]; then
                # Extract everything after "\image " and read into an array
                read -ra IMG_PATHS <<< "${line#\\image }"
                
                # Loop through every image path provided
                for IMG_PATH in "${IMG_PATHS[@]}"; do
                    if [ -f "$IMG_PATH" ]; then
                        MIME_TYPE=$(file -b --mime-type "$IMG_PATH")
                        B64_DATA=$(base64 -w 0 "$IMG_PATH")
                        
                        # Append image to staging payload
                        jq --arg mime "$MIME_TYPE" --arg data "$B64_DATA" \
                        '. += [{"inlineData": {"mimeType": $mime, "data": $data}}]' \
                        "$STAGING_FILE" > "$TEMP_FILE" && mv "$TEMP_FILE" "$STAGING_FILE"
                        
                        echo "System: Image attached -> $IMG_PATH ($MIME_TYPE)"
                    else
                        echo "System Error: Image file not found at '$IMG_PATH'. Skipping."
                    fi
                done
                FIRST_LINE=true # Reset so we can accept text or another image on the next line
                continue
            fi
        fi

        # Global Escape and Termination Clauses
        if [[ "$line" == "END" ]]; then
            break
        fi
        if [[ "$line" == "exit" || "$line" == "quit" ]]; then
            echo "System: Disengaging runtime thread. Local state matrices preserved."
            # Cleanup temporary files before exit
            rm -f staging_*.json temp_*.json
            exit 0
        fi
        
        USER_INPUT+="$line"$'\n'
    done

    # 7. Append String Context into Local Staging Array
    if [ -n "$(echo "$USER_INPUT" | tr -d '[:space:]')" ]; then
        jq --arg txt "$USER_INPUT" '. += [{"text": $txt}]' "$STAGING_FILE" > "$TEMP_FILE" && mv "$TEMP_FILE" "$STAGING_FILE"
    fi

    # Sanity check: Ensure staging array isn't empty before making API call
    STAGING_LENGTH=$(jq 'length' "$STAGING_FILE")
    if [ "$STAGING_LENGTH" -eq 0 ]; then
         echo "System Notification: Empty input rejected. Refreshing buffer loop."
         continue
    fi

    # Move staged parts into the master history tracker
    jq --slurpfile parts "$STAGING_FILE" '.contents += [{"role": "user", "parts": $parts[0]}]' "$HISTORY_FILE" > "$TEMP_FILE" && mv "$TEMP_FILE" "$HISTORY_FILE"
    
    # Reset staging array for the next turn
    echo '[]' > "$STAGING_FILE"

    echo ""
    echo "[Transmitting Multimodal Frame to Remote Server...]"

    # 8. Execute Network Request 
    RESPONSE=$(curl -s -X POST "$API_URL" \
        -H 'Content-Type: application/json' \
        -d @"$HISTORY_FILE")

    # 9. Extract Server Values and Handle Parsing Failures
    SERVER_RESPONSE=$(echo "$RESPONSE" | jq -r '.candidates[0].content.parts[0].text' 2>/dev/null)

    if [ "$SERVER_RESPONSE" == "null" ] || [ -z "$SERVER_RESPONSE" ]; then
        echo "Critical Parsing Exception: API network loop error. Response Payload Dump:"
        echo "$RESPONSE"
        
        # Safe Rollback: Extract and delete the last unparsed input to preserve context chain integrity
        jq 'del(.contents[-1])' "$HISTORY_FILE" > "$TEMP_FILE" && mv "$TEMP_FILE" "$HISTORY_FILE"
        continue
    fi

    # 10. Formatted Output Stream Display
    echo ""
    echo "Server Response:"
    echo "------------------------------------------------------------------------"
    echo "$SERVER_RESPONSE"
    echo "------------------------------------------------------------------------"

    # 11. Sync Server Metadata State back into Local History File Tracker
    jq --arg msg "$SERVER_RESPONSE" '.contents += [{"role": "model", "parts": [{"text": $msg}]}]' "$HISTORY_FILE" > "$TEMP_FILE" && mv "$TEMP_FILE" "$HISTORY_FILE"
done








"""
yum install -y python3







cat << 'EOF' > convert_to_txt.py
import json
import sys

def convert_notebook(input_file):
    # Change the output extension to .txt
    output_file = input_file.replace('.ipynb', '.txt')
    
    with open(input_file, 'r', encoding='utf-8') as f:
        notebook = json.load(f)
        
    with open(output_file, 'w', encoding='utf-8') as f:
        for cell in notebook.get('cells', []):
            # Extract both code and markdown text exactly as they are
            for line in cell.get('source', []):
                f.write(line)
            # Add a couple of blank lines between cells for readability
            f.write('\n\n')
                
    print(f"Success! Converted '{input_file}' to '{output_file}'")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python convert_to_txt.py <your_notebook.ipynb>")
    else:
        convert_notebook(sys.argv[1])
EOF







python3 convert_to_txt.py ASU_AI_Python.ipynb
"""
