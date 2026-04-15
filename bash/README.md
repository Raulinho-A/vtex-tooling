# Bash Tooling

## Purpose

This folder contains small Bash utilities to improve the VTEX development workflow.

Current scripts:

- `vtex-prompt.sh`: dynamically adds the current VTEX account and workspace to the shell prompt, only when inside a VTEX project
- `fspreview.sh`: opens FastStore draft preview URLs in your local environment

## Installation


1. Ensure the script exists in your tooling directory:
```
~/vtex-tooling/bash/
```

2. Add the required lines for the specific .sh file to the end of your ~/.bashrc file
   

```bash
# vtex-prompt.sh
source ~/vtex-tooling/bash/vtex-prompt.sh

# fspreview.sh
source ~/vtex-tooling/bash/fspreview.sh
alias fsp='fspreview'
```

3. Reload your shell:
```bash
source ~/.bashrc
```

## fspreview

`fspreview` transforms a FastStore CMS preview URL (or query string) into a local preview endpoint, allowing draft content to be rendered in localhost.

### Usage

#### Default usage (clipboard). 

Copy a FastStore preview URL from the CMS, then run:

```
fsp
```

The command will:
- read the preview URL from the clipboard
- extract the required query parameters (contentType, documentId, versionId)
- build a local preview URL
- open it in your browser (if supported)

#### Custom port
```
fsp 3001
```
#### Manual input

You can also pass a full preview URL or query string:

```
fsp 3000 "https://<account>.vtex.app/api/preview?contentType=...&documentId=...&versionId=..."
```

#### Notes:
- The command relies on clipboard content when no argument is provided.
- Input is validated to ensure required preview parameters are present.
- In WSL environments, installing wslu enables automatic browser opening via wslview.

---

## vtex-prompt

`vtex-prompt.sh` dynamically appends the current VTEX account and workspace to the shell prompt.

It only displays the VTEX context when the current directory is detected as a VTEX project.

### Detection rules

The VTEX context is shown when the current Git repository matches common VTEX structures, such as:

- VTEX IO / Store Framework projects
- FastStore projects

### Behavior

Adds VTEX context dynamically:

```
user@host ~/project [account:workspace]$
```

---