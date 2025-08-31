#!/bin/bash

# Tool Usage Logger
# Logs all tool usage for tracking and debugging purposes
# No external dependencies required

# Create logs directory if it doesn't exist
LOG_DIR=".claude/logs"
mkdir -p "$LOG_DIR"

# Log file with date
LOG_FILE="$LOG_DIR/tool-usage-$(date +%Y%m%d).log"

# Get timestamp
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Parse environment variables passed by Claude Code
TOOL_NAME="${CLAUDE_TOOL_NAME:-unknown}"
TOOL_INPUT="${CLAUDE_TOOL_INPUT:-}"
TOOL_STATUS="${CLAUDE_TOOL_STATUS:-success}"

# Create log entry
LOG_ENTRY="[$TIMESTAMP] Tool: $TOOL_NAME | Status: $TOOL_STATUS"

# Add input preview if not too long
if [ -n "$TOOL_INPUT" ] && [ ${#TOOL_INPUT} -lt 200 ]; then
    LOG_ENTRY="$LOG_ENTRY | Input: ${TOOL_INPUT:0:200}"
fi

# Write to log file
echo "$LOG_ENTRY" >> "$LOG_FILE"

# Keep only last 7 days of logs
find "$LOG_DIR" -name "tool-usage-*.log" -mtime +7 -delete 2>/dev/null

# Always exit successfully to not block tool execution
exit 0