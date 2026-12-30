#compdef kubetail kt=kubetail

local context state state_descr line
local -A opt_args
local -a query_args namespace_args candidates
local selected_context selected_namespace

_arguments \
    '(-n --namespace)'{-n,--namespace}'[Kubernetes namespace]:namespace:->namespaces' \
    '(-t --context)'{-t,--context}'[Kubernetes context]:context:->contexts' \
    '1:pod:->pods'

selected_context=${opt_args[-t]:-${opt_args[--context]}}
selected_namespace=${opt_args[-n]:-${opt_args[--namespace]:-$KUBETAIL_NAMESPACE}}
[[ -n $selected_context ]] && query_args+=("--context=$selected_context")

case $state in
    contexts)
        candidates=(${(f)"$(kubectl config get-contexts -o=name 2>/dev/null)"})
        ;;
    namespaces)
        candidates=(${(f)"$(kubectl "${query_args[@]}" get namespaces -o=jsonpath='{range .items[*].metadata.name}{@}{"\n"}{end}' 2>/dev/null)"})
        ;;
    pods)
        [[ -n $selected_namespace ]] && namespace_args+=(--namespace "$selected_namespace")
        candidates=(${(f)"$(kubectl "${query_args[@]}" get pods "${namespace_args[@]}" --no-headers 2>/dev/null | awk '{print $1}')"})
        ;;
esac

compadd -- "${candidates[@]}"
