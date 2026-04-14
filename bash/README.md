# fspreview

## Purpose

`fspreview` is a small Bash utility designed to streamline FastStore development workflows.

It takes a FastStore CMS preview URL (or query string) and transforms it into a local preview endpoint, allowing you to quickly visualize draft content in your local environment.

## Installation

1. Ensure the script exists in your tooling directory:
```
~/vtex-tooling/bash/fspreview.sh
```


2. Load the function into your shell by adding the following lines at the end of your `~/.bashrc` file:

```bash
source ~/vtex-tooling/bash/fspreview.sh
alias fsp='fspreview'
```

3. Reload your shell:
```bash
source ~/.bashrc
```

## Usage

### Default usage (clipboard). 

Copy a FastStore preview URL from the CMS, then run:

```
fsp
```

The command will:
- read the preview URL from the clipboard
- extract the required query parameters (contentType, documentId, versionId)
- build a local preview URL
- open it in your browser (if supported)

### Custom port
```
fsp 3001
```
### Manual input

You can also pass a full preview URL or query string:

```
fsp 3000 "https://<account>.vtex.app/api/preview?contentType=...&documentId=...&versionId=..."
```

#### Notes:
- The command relies on clipboard content when no argument is provided.
- Input is validated to ensure required preview parameters are present.
- In WSL environments, installing wslu enables automatic browser opening via wslview.

---
