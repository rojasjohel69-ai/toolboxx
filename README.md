# toolboxx
This repository includes scripts I use for my homework to make it easy, faster and automatic. You can find every type of script, automatizations or CLI tools. To contribute to this repository, follow these rules
1. The script can't contain malicius malware, viurs, keylogger, backdoors or any type of exploit, the script will be **inmediately rehttps://github.com/rojasjohel69-ai/toolboxx/tree/mainmoved** and the **contributor will be banned**
2. The scripts provided **as-in**, use them at your own risk
3. Every script you upload, must have a short description of what it does and how to use it
4. (Recomendation) Include a --help or -h flag to print the usage
5. Accepted: PowerShell, Bash, Python, PHP, QML, JavaScript, TypeScript, Lua, Ruby, 
6. QML widgets has to include a description and properties

**SRUCTURE**:

### script_name.sh
**What it does**: One-liner or some lines explaining the porpuse
**Usage**: 
```bash
./script_name.sh --example
./script_name.sh --help
```
## Scripts
### ia-agents.sh
**What it does**: Automate and set up the installation of AI agents with npm
**Usage**
```bash
./ia-agents.sh
```
### incus_manager.sh
**What it does**: Manage Incus containers (create, launch, stop, start, ...)
**Usage**:
```bash
./incus_manager.sh --help
./incus_manager [command] [container name]
```

### upgrade_arch.sh
**What it does**: Update, clean cache and clean orphan dependencies
**Usage**: 
```bash
./upgrade_arch.sh [command]
```
### venv.sh
**What it does**: Starts a python enviroment
**Usage**:
```bash
source ./venv.sh
$ deactivate #To desactuvate the enviroment
```

### auxiliar.sh
**What it does**: Organice your directory. Shows the changes before apply
**Usage**:
```bash
./auxiliar.sh --organice
./auxiliar.sh --organice --apply
```

### gen_hash.sh
**What it does**: Create a random password using the wordlists of SecLists
The purpose of this script is to practice Password Cracking with wordlists, masks and rules
**Usage**:
```bash
./gen_hash.sh
```
