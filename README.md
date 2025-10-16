# FSE-ViVeTool-Installer

## Overview

This PowerShell script provides a safe and easy way to enable the hidden **Full-Screen Experience (FSE)** feature on Windows. It automates all the necessary steps, so you don't have to deal with manual registry edits, file extractions, or complex command-line actions.

**Note:** This feature is currently only available to users who are part of the **Windows Insider Program**. You must be enrolled in the program and running a supported Insider build for this script to work correctly.

The script ensures a smooth and error-free process by including several failsafes, such as an Administrator check, download and extraction validation, and post-execution verification of the ViVeTool commands and registry changes.

---

## Features

-   **Automated Installation:** Downloads and sets up the required ViVeTool files for you.
-   **No Manual Registry Edits:** Safely applies all necessary registry modifications without user intervention.
-   **Robust Error Handling:** Checks for common issues like lack of administrator rights, failed downloads, or command failures and provides clear, actionable feedback.
-   **Detailed Logging:** Creates a log file (`Xbox_Fullscreen_Setup.log`) in the same directory as the script to document every step and any errors encountered.
-   **Simple to Use:** Just run the script and follow the on-screen prompts.

---

## How to Use

To install the Full-Screen Experience (FSE) feature, simply follow these steps:

1.  **Download the Files:** Place both the `Xbox_Fullscreen_Setup.ps1` and `startscript.bat` files in the same folder.
2.  **Run as Administrator:** Right-click the **`startscript.bat`** file and select **"Run as Administrator."** This is required for the script to make system-level changes and bypass the PowerShell execution policy.
3.  **Follow Prompts:** The script will guide you through the process, pausing at key steps to inform you of its progress.
4.  **Restart Your PC:** After the script completes successfully, **you must restart your computer** for the changes to take effect.
5.  **Enjoy FSE:** After the restart, navigate to **Settings > Gaming** to find the new "Full screen experience" tab.

---

## Troubleshooting

-   **"This script must be run with Administrator privileges"**: Close the window, right-click the `startscript.bat` file, and select **"Run as Administrator."**
-   **"Failed to download ViveTool"**: Check your internet connection or try running the script again. The download link may be temporarily unavailable.
-   **"ERROR" Messages**: If any error occurs, a detailed message will be displayed on the screen, and a full report will be saved in the `Xbox_Fullscreen_Setup.log` file for further troubleshooting.