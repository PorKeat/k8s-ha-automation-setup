default:
    @just --list

deploy:
    ansible-playbook playbooks/main.yaml

deploy-verbose:
    ansible-playbook playbooks/main.yaml -vvv

ping:
    ansible all -m ping

list-structure:
    find . -not -path './venv/*' -not -path './.git/*' | sort

graph-inventory:
    ansible-inventory --graph