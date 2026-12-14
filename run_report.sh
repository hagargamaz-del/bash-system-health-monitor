
#!/bin/bash

# Restrict permissions on newly created files
umask 077

# Project directories

project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

reports_dir="$project_dir/reports"
logs_dir="$project_dir/logs"

mkdir -p "$reports_dir" "$logs_dir" || exit 1

# Generate timestamp

timestamp=$(date "+%Y-%m-%d_%H%M%S")

# Define output files

report_file="$reports_dir/report_${timestamp}.txt"
execution_log="$logs_dir/execution.log"
error_log="$logs_dir/errors.log"

# Log execution start

echo "[$(date '+%F %T')] [INFO] Report execution started" >> "$execution_log"

# Execute the system report

bash "$project_dir/system_report" > "$report_file" 2>> "$error_log"

# Capture exit code immediately

exit_code=$?

# Evaluate execution status

if [ "$exit_code" -eq 0 ]; then

    echo "[$(date '+%F %T')] [SUCCESS] Report generated: $report_file" >> "$execution_log"

    echo "Report generated successfully."
    echo "Location: $report_file"

else

    echo "[$(date '+%F %T')] [ERROR] Report failed. Exit code: $exit_code" >> "$execution_log"

    echo "Report generation failed."
    echo "Check: $error_log"

fi
# Report retention policy

if [ "$exit_code" -eq 0 ]; then

    find "$reports_dir" \
        -type f \
        -name "report_*.txt" \
        -mmin +10080 \
        -delete 2>> "$error_log"

    if [ "$?" -eq 0 ]; then
        echo "[$(date '+%F %T')] [INFO] Retention cleanup completed" >> "$execution_log"
    else
        echo "[$(date '+%F %T')] [ERROR] Retention cleanup failed" >> "$execution_log"
        exit_code=1
    fi

fi
exit "$exit_code"
