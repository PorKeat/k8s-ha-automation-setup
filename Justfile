default:
    @just --list

deploy:
    ansible-playbook playbooks/main.yaml

deploy-gcp:
    ansible-playbook playbooks/main.yaml --tags gcp

deploy-k8s:
    ansible-playbook playbooks/main.yaml --tags k8s

deploy-verbose:
    ansible-playbook playbooks/main.yaml -vvv

ping:
    ansible all -m ping

list-structure:
    find . -not -path './venv/*' -not -path './.git/*' | sort

graph-inventory:
    ansible-inventory --graph