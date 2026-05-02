# Git Repo Manager Pro

A powerful Bash script for managing multiple Git repositories efficiently. This tool provides a menu-driven interface to perform common Git operations on one or more repositories simultaneously.

## Features

### Account Management
- **Sign In**: Configure global Git user name and email
- **Log Out**: Clear global Git account settings
- **Switch Account**: Quickly switch between predefined accounts (Work, Personal, Open Source)
- **Show Current Account**: Display the currently configured Git account

### Repository Operations
- **Clone Repositories**: Clone multiple repositories from URLs
- **Pull Repositories**: Update all repositories with latest changes
- **Push Repositories**: Add, commit, and push changes (with automated commit message)
- **Status Check**: Show working directory status for repositories
- **Switch Branch**: Change to a specified branch across repositories
- **Show Log**: Display recent commit history
- **Show Diff**: Display unstaged changes
- **Stash Changes**: Temporarily save uncommitted changes

## Usage

1. Make the script executable:
   ```bash
   chmod +x git_automation.sh
   ```

2. Run the script:
   ```bash
   ./git_automation.sh
   ```

3. Use the interactive menu to select operations.

### Auto-Detection
For repository operations (options 5-12), you can:
- Enter repository URLs separated by spaces
- Leave empty to auto-detect all directories in the current folder as repositories

### Parallel Processing
Operations like clone, pull, push, branch switch, and stash run in parallel for better performance with multiple repositories.

## Requirements

- Bash shell
- Git installed and configured
- Internet connection for remote operations

## Files Generated

- `git_manager.log`: Detailed log of all Git operations
- `results.tmp`: Temporary file for operation results (auto-deleted after session)

## Color Coding

- Blue: Information and status
- Green: Successful operations
- Yellow: Warnings and skips
- Red: Errors and failures
- Cyan: Menus and banners

## Safety Notes

- The push operation automatically commits all changes with the message "Automated commit"
- Use with caution in production repositories
- Always review changes before pushing

## License

This project is open source. Feel free to modify and distribute.