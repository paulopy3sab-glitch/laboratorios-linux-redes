
#!/bin/bash

# Recebe o IP de origem e o IP de destino do monitor.
if [[ $# -ne 2 ]]; then
    echo "Uso: $0 IP_ORIGEM IP_DESTINO"
    exit 1
fi

ORIGEM="$1"
DESTINO="$2"

# O bloqueio exige privilégios administrativos.
if [[ $EUID -ne 0 ]]; then
    echo "Erro: execute este script como root."
    exit 1
fi

# Valida endereços IPv4.
validar_ipv4() {
    local ip="$1"
    local octeto
    local -a partes

    [[ "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1

    IFS='.' read -r -a partes <<< "$ip"

    for octeto in "${partes[@]}"; do
        (( 10#$octeto <= 255 )) || return 1
    done
}

if ! validar_ipv4 "$ORIGEM" || ! validar_ipv4 "$DESTINO"; then
    echo "Erro: endereço IPv4 inválido."
    exit 1
fi

# Verifica se a regra já existe.
if iptables -C FORWARD -i eth3 -s "$ORIGEM" -d "$DESTINO" -j DROP 2>/dev/null; then
    echo "Bloqueio já existente: $ORIGEM -> $DESTINO."
else
    if iptables -I FORWARD 1 -i eth3 -s "$ORIGEM" -d "$DESTINO" -j DROP; then
        echo "Bloqueio aplicado: $ORIGEM -> $DESTINO."
    else
        echo "Erro ao aplicar o bloqueio."
        exit 1
    fi
fi

