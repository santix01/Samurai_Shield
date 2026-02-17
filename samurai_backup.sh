#!/bin/bash

# ==========================================
# SAMURAI SHIELD - AUTO-DETECT BACKUP
# ISO 27001 Proof of Concept (Control A.12.3)
# ==========================================

# --- CONFIGURACIÓN ---
SOURCE_DIR="${SOURCE_DIR:-test_data}"
USER_NAME=$(whoami)

# Colors
BLUE='\033[1;34m'
CYAN='\033[1;36m'
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' 

# --- Helper Functions ---

log_msg() {
    echo -e "${CYAN}[$(date '+%Y-%m-%d %H:%M:%S')] [INFO]${NC} $1"
}

success_msg() {
    echo -e "${GREEN}[$(date '+%Y-%m-%d %H:%M:%S')] [OK]${NC} $1"
}

error_msg() {
    echo -e "${RED}[$(date '+%Y-%m-%d %H:%M:%S')] [ERROR] $1${NC}"
    exit 1
}

ascii_art() {
    echo -e "${BLUE}"
    cat << "EOF"
                SHIELD ACTIVATED
          /| _________________________________
    O|===|* >_________________________________>
          \|
     ____    _    __  __ _   _ ____      _    ___ 
    / ___|  / \  |  \/  | | | |  _ \    / \  |_ _|
    \___ \ / _ \ | |\/| | | | | |_) |  / _ \  | | 
     ___) / ___ \| |  | | |_| |  _ <  / ___ \ | | 
    |____/_/   \_\_|  |_|\___/|_| \_\/_/   \_\___|
             S H I E L D  -  A U T O M A T I C
EOF
    echo -e "${NC}"
}

spinner() {
    local pid=$1
    local delay=0.1
    local spinstr='|/-\'
    while ps -p $pid > /dev/null; do
        local temp=${spinstr#?}
        printf " [%c]  " "$spinstr"
        local spinstr=$temp${spinstr%"$temp"}
        sleep $delay
        printf "\b\b\b\b\b\b"
    done
    printf "    \b\b\b\b"
}

# --- Nueva Lógica de Detección ---

detect_usb() {
    log_msg "Buscando unidades externas disponibles..."
    
    # Buscamos directorios en /media/$USER que sean puntos de montaje
    MAP_DRIVES=($(findmnt -lnvo TARGET | grep "/media/$USER"))

    if [ ${#MAP_DRIVES[@]} -eq 0 ]; then
        error_msg "No se detectó ningún USB en /media/$USER. Conecte una unidad primero."
    elif [ ${#MAP_DRIVES[@]} -gt 1 ]; then
        log_msg "${YELLOW}Se detectaron múltiples unidades:${NC}"
        select opt in "${MAP_DRIVES[@]}"; do
            if [ -n "$opt" ]; then
                REAL_MOUNT="$opt"
                break
            else
                echo "Selección no válida."
            fi
        done
    else
        REAL_MOUNT="${MAP_DRIVES[0]}"
        success_msg "Unidad detectada automáticamente: $REAL_MOUNT"
    fi
    
    # Definimos la carpeta de backup dentro del USB encontrado
    BACKUP_DIR="$REAL_MOUNT/Copia_Samurai"
}

# --- Main Logic ---

main() {
    clear
    ascii_art
    
    log_msg "Iniciando Sistema Samurai Shield..."
    
    if [ ! -d "$SOURCE_DIR" ]; then
        error_msg "El directorio de origen '$SOURCE_DIR' no existe."
    fi

    # 1. Detección automática del hardware
    detect_usb

    # 2. Realizar Backup
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    
    if ! mkdir -p "$BACKUP_DIR"; then
        error_msg "No se pudo crear la carpeta en el USB: $BACKUP_DIR"
    fi

    BACKUP_FILE="$BACKUP_DIR/backup_$TIMESTAMP.tar.gz"
    log_msg "Comprimiendo '$SOURCE_DIR' en la unidad externa..."
    
    tar -czf "$BACKUP_FILE" "$SOURCE_DIR" 2>/dev/null &
    TAR_PID=$!
    spinner $TAR_PID
    
    if wait $TAR_PID; then
        success_msg "Copia Samurai creada: $(basename "$BACKUP_FILE")"
    else
        error_msg "Falló la compresión del backup."
    fi

    # 3. Verificación de Integridad
    log_msg "Calculando Hash SHA256..."
    sha256sum "$BACKUP_FILE" > "${BACKUP_FILE}.sha256"
    HASH=$(awk '{print $1}' "${BACKUP_FILE}.sha256")
    echo -e "${GREEN}   >>> SHA256: $HASH${NC}"

    # 4. EJECUCIÓN DEL AIR-GAP (Aislamiento)
    log_msg "Activando protocolo Air-Gap (Desmontando $REAL_MOUNT)..."
    sync # Asegura que los datos se escriban físicamente antes de salir
    
    if sudo umount "$REAL_MOUNT"; then
        success_msg "¡Unidad expulsada con éxito!"
        echo -e "${YELLOW}>>> Ya puedes retirar físicamente el disco. Seguridad Garantizada.${NC}"
    else
        error_msg "El disco está ocupado. Cierra cualquier ventana de archivos abierta en el USB."
    fi
    
    echo ""
    echo -e "${CYAN}=== SESIÓN COMPLETADA CON ÉXITO ===${NC}"
}

main
