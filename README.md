# AETHER

AETHER is a personal Windows 11 voice assistant built with Python. Planned features include the wake phrase **“Hey Aether”**, hybrid local/cloud AI, speech recognition, text-to-speech, and permission-controlled Windows automation.

This repository currently contains the initial application scaffold and Windows build pipeline. Voice capture, wake-word detection, AI providers, and automation are planned modules, not implemented features yet.

## Requirements

- Windows 11
- WSL 2 with Ubuntu
- Windows Python 3.11 or newer, available as py or python
- PowerShell
- Internet access during the first build

## Build a Windows executable from WSL

Keep the repository on the Windows filesystem, for example under /mnt/c/Users/YourUser/Projects/aether-assistant, then run:

    chmod +x build.sh
    ./build.sh

The Bash script calls Windows PowerShell. PowerShell creates a temporary Windows virtual environment, installs dependencies and PyInstaller, and builds dist/AETHER.exe.

The temporary .build-venv and intermediate build directory are removed after the build. The final executable and AETHER.spec are retained. Pip's download cache is not deleted.

**Important:** PyInstaller builds for the operating system on which it runs. This pipeline deliberately uses native Windows Python; it does not try to convert a Linux executable into a Windows executable.

## Run from source on Windows

    py -3.11 -m venv .venv
    .venv\Scripts\Activate.ps1
    python -m pip install --upgrade pip
    pip install -r requirements.txt
    python -m app.main

## Local AI

Ollama is intended to be an optional, separately installed local model service. Model files are not bundled into AETHER.exe. The initial scaffold does not yet connect to Ollama or a cloud provider.

## Project structure

- app/core/ — orchestration, routing, permissions, conversation state
- app/ai/ — AI provider integrations
- app/voice/ — wake word, speech-to-text, text-to-speech
- app/tools/ — approved Windows actions
- app/memory/ — local SQLite storage
- app/ui/ — desktop interface
- scripts/ — native Windows build implementation

## Safety and privacy principles

- No unrestricted shell or PowerShell execution.
- Ask before sensitive or destructive actions.
- Never silently upload private files, screenshots, or conversation content.
- Make cloud processing visible and opt-in.
- Keep memory local by default.
