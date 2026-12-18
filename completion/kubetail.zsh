#compdef kubetail kt=kubetail

_kubetail_namespaces() {
    local -a namespaces
    namespaces=(${(f)"$(kubectl get namespaces -o=jsonpath='{range .items[*].metadata.name}{@}{"\n"}{end}' 2>/dev/null)"})
    _describe 'namespace' namespaces
}

_kubetail_pods() {
    local -a pods
    pods=(${(f)"$(kubectl get pods --no-headers 2>/dev/null | awk '{print $1}')"})
    _describe 'pod' pods
}

_arguments \
    '(-n --namespace)'{-n,--namespace}'[Kubernetes namespace]:namespace:_kubetail_namespaces' \
    '1:pod:_kubetail_pods'
