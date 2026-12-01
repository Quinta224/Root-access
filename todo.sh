#!/bin/bash

TASK_FILE="tasks.txt"


touch "$TASK_FILE"

add_task() {
    echo "--- Add New Task ---"
    read -p "Enter task description: " desc
    if [[ -z "$desc" ]]; then
        echo "Error: Task description cannot be empty."
        return
    fi

    read -p "Enter priority (High/Medium/Low): " priority
    case "${priority,,}" in
        high) priority="High" ;;
        medium) priority="Medium" ;;
        low) priority="Low" ;;
        *) echo "Invalid priority. Defaulting to Medium."; priority="Medium" ;;
    esac

    read -p "Enter due date (YYYY-MM-DD): " due_date
    if [[ -z "$due_date" ]]; then
        due_date="None"
    fi

    # Generate next ID
    if [[ ! -s "$TASK_FILE" ]]; then
        id=1
    else
        last_id=$(tail -n 1 "$TASK_FILE" | cut -d'|' -f1)
        id=$((last_id + 1))
    fi

    echo "$id|$desc|$priority|$due_date|Pending" >> "$TASK_FILE"
    echo "Task #$id added successfully!"
}

view_tasks() {
    echo "--- Your To-Do List ---"
    if [[ ! -s "$TASK_FILE" ]]; then
        echo "No tasks found."
        return
    fi

    printf "%-4s | %-30s | %-8s | %-12s | %-10s\n" "ID" "Description" "Priority" "Due Date" "Status"
    echo "--------------------------------------------------------------------------"
    awk -F'|' '{ printf "%-4s | %-30s | %-8s | %-12s | %-10s\n", $1, $2, $3, $4, $5 }' "$TASK_FILE"
}

complete_task() {
    view_tasks
    [[ ! -s "$TASK_FILE" ]] && return

    read -p "Enter Task ID to mark as Completed: " target_id
    if grep -q "^${target_id}|" "$TASK_FILE"; then
        awk -F'|' -v id="$target_id" 'BEGIN {OFS="|"} { if ($1 == id) $5="Completed"; print }' "$TASK_FILE" > temp.txt && mv temp.txt "$TASK_FILE"
        echo "Task #$target_id marked as Completed!"
    else
        echo "Error: Task ID $target_id not found."
    fi
}

delete_task() {
    view_tasks
    [[ ! -s "$TASK_FILE" ]] && return

    read -p "Enter Task ID to delete: " target_id
    if grep -q "^${target_id}|" "$TASK_FILE"; then
        grep -v "^${target_id}|" "$TASK_FILE" > temp.txt && mv temp.txt "$TASK_FILE"
        echo "Task #$target_id deleted."
    else
        echo "Error: Task ID $target_id not found."
    fi
}

search_tasks() {
    read -p "Enter keyword or status (e.g., Pending, High): " keyword
    echo "--- Search Results ---"
    grep -i "$keyword" "$TASK_FILE" | awk -F'|' '{ printf "%-4s | %-30s | %-8s | %-12s | %-10s\n", $1, $2, $3, $4, $5 }'
}

# Main Menu Loop
while true; do
    echo ""
    echo "=================================="
    echo "   PERSONAL TO-DO LIST MANAGER    "
    echo "=================================="
    echo "1. Add a Task"
    echo "2. View All Tasks"
    echo "3. Mark Task as Completed"
    echo "4. Delete a Task"
    echo "5. Search / Filter Tasks"
    echo "6. Exit"
    echo "=================================="
    read -p "Choose an option (1-6): " choice

    case $choice in
        1) add_task ;;
        2) view_tasks ;;
        3) complete_task ;;
        4) delete_task ;;
        5) search_tasks ;;
        6) echo "Goodbye!"; exit 0 ;;
        *) echo "Invalid option. Please enter a number between 1 and 6." ;;
    esac
done
