# Ollama Linux Environment (GitHub Actions)

This repository provides a complete, production-ready Debian/Ubuntu Linux environment running on GitHub Actions. It is designed to run for up to 6 hours continuously, offering an isolated workspace equipped with common development tools, networking utilities, and an integrated Ollama setup.

## ⚠️ Important Limitations of GitHub Actions

* **Temporary Runner**: The GitHub Actions runner provides a temporary virtual machine. It is NOT a permanent Virtual Private Server (VPS).
* **Ephemeral Environment**: Once the 6-hour job completes (or fails), the environment and its disks are completely destroyed.
* **Storage Limitations**: Any generated data, models, or logs must be downloaded via GitHub Artifacts before the job completes. Caches and artifacts are not equivalent to persistent disk storage and are subject to expiration.
* **Maximum Runtime**: The maximum possible runtime for a single GitHub Actions job is 360 minutes (6 hours). This workflow is designed to stay alive for precisely this limit, but it cannot exceed it.
* **Network Exposure**: By default, the environment runs Tailscale. During the workflow startup, it will pause and provide a Tailscale login link in the logs. Once you log in, Ollama binds to `0.0.0.0:11434`, making it securely accessible from your local machine over the Tailscale VPN.

## Repository Folder Structure

```text
.
├── .github
│   └── workflows
│       └── main.yml        # The main GitHub Actions workflow
├── scripts
│   ├── setup.sh            # Installs essential utilities and tools
│   ├── setup_tailscale.sh  # Installs and connects Tailscale
│   ├── setup_ollama.sh     # Installs Ollama, pulls the model, and runs inference
│   └── monitor.sh          # Periodic health check script (CPU, RAM, Disk, etc.)
└── README.md
```

Inside the active runner, a workspace is created at `${{ github.workspace }}/env_workspace` with the following structure:
* `apps/`: Application files
* `config/`: Configuration
* `data/`: Generated data
* `models/`: Ollama models and related data
* `logs/`: Application and system logs (e.g., monitor.sh and Ollama server logs)
* `cache/`: Download caches
* `temp/`: Temporary files
* `backups/`: Backup archives

## Prerequisites & Configuring GitHub Secrets

1. If you plan to add integrations (like ngrok, Tailscale, or external API keys), go to your GitHub repository settings: `Settings > Secrets and variables > Actions > New repository secret`.
2. Do **NOT** hardcode API keys, tokens, or passwords in your scripts. Reference them in the workflow using `${{ secrets.YOUR_SECRET_NAME }}`.

## Starting the Workflow

This workflow uses the `workflow_dispatch` trigger, meaning it must be started manually.

1. Go to the **Actions** tab in your repository.
2. Click on **Linux Environment & Ollama Setup** in the left sidebar.
3. Click the **Run workflow** dropdown button.
4. (Optional) Provide a specific Ollama model to test in the `model_name` field (default is `hf.co/RavichandranJ/Dolphin3-Cyber-8B-GGUF:Q2_K`).
5. Click the green **Run workflow** button.

## Connecting via Tailscale
1. After starting the workflow, open the running job's logs.
2. Click on the **Setup Tailscale & Wait for Login** step.
3. You will see a login URL printed in the logs. Click it and authenticate with your Tailscale account.
4. The workflow will resume, print the assigned IP, and then start Ollama.
5. On your own computer (which must also be logged into Tailscale), you can now access Ollama at `http://<TAILSCALE_IP>:11434`.

## Accessing Logs and Artifacts

1. While the workflow is running, you can click on the active job to view real-time logs.
2. The **Start Monitoring & Keep-Alive** step will run continuously, logging the output.
3. Once the workflow finishes (either by hitting the 6-hour timeout or being manually cancelled), the `Compress Workspace & Backup` step will execute.
4. A compressed archive containing the entire workspace (including logs, data, and models) will be uploaded.
5. You can download this archive from the **Artifacts** section at the bottom of the completed workflow run summary page.

## Installing and Testing Ollama

Ollama installation and testing are fully automated within the workflow (`scripts/setup_ollama.sh`). 

During the job:
1. Ollama is downloaded and installed via the official install script.
2. The service is started in the background on `0.0.0.0:11434` (accessible over Tailscale).
3. The specified model is pulled (default: `hf.co/RavichandranJ/Dolphin3-Cyber-8B-GGUF:Q2_K`).
4. A test inference request is sent to the local API via `curl` to verify it works.
5. Output from this test is logged in the "Setup & Test Ollama" workflow step.

## Troubleshooting

* **Workflow stops early:** If the workflow is idle or abruptly cancelled without reaching 6 hours, check your GitHub Actions quota/billing limits.
* **Ollama out of memory/crashes:** GitHub Actions standard runners have roughly 7GB of RAM. Do not attempt to load large models (e.g., 70B parameters or heavily quantized 13B/14B models if they exceed memory limits). Stick to smaller models (0.5B to 7B parameters) for stable inference.
* **Backup missing:** If the runner crashes completely (e.g., kernel panic, OOM killer targeting the runner agent), the `always()` condition for backup may not execute. Ensure your models/processes stay within the ~7GB RAM limit.
