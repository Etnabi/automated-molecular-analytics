#!/bin/bash

echo "🚀 Bienvenido al asistente de simulación Martini"

# Preguntar parámetros básicos
read -p "🔹 Nombre del archivo PDB de entrada (default: 1molecules_cg.pdb): " PDB_INPUT
PDB_INPUT=${PDB_INPUT:-1molecules_cg.pdb}

read -p "🔹 Nombre del archivo de topología (default: topol.top): " TOP_FILE
TOP_FILE=${TOP_FILE:-topol.top}

read -p "🔹 Tamaño de la caja (e.g., 25 25 25): " BOX_SIZE
read -p "🔹 Número de moléculas a insertar: " NMOL

read -p "🔹 Nombre del tipo de molécula (como aparece en topol.top): " MOL_NAME

# Archivos MDP
MDP_MINIMIZATION="minimization.mdp"
MDP_EQUILIBRATION="equilibration_npt.mdp"
MDP_DYNAMIC="dynamic.mdp"
WATER="water.gro"

# Verifica existencia
if [ ! -f "$PDB_INPUT" ]; then
    echo "❌ No se encuentra el archivo $PDB_INPUT"
    exit 1
fi

if [ ! -f "$TOP_FILE" ]; then
    echo "❌ No se encuentra el archivo de topología $TOP_FILE"
    exit 1
fi

#echo "🔧 Corrigiendo topología..."
# Buscar y reemplazar la línea de la molécula en topol.top
#if grep -q "^$MOL_NAME" "$TOP_FILE"; then
 
#sed -i "s/^$MOL_NAME.*/$MOL_NAME       $NMOL/" "$TOP_FILE"
   #echo "✅ Topología actualizada con $NMOL moléculas de $MOL_NAME"
#else
    #echo "⚠️ No se encontró $MOL_NAME en $TOP_FILE. Añadiéndolo..."
    #echo -e "$MOL_NAME       $NMOL" >> "$TOP_FILE"

#fi


# agregar iones para carga cero



# Crear caja
echo "📦 Creando caja de $BOX_SIZE..."
gmx editconf -f $PDB_INPUT -o sistem_box.gro -bt cubic -box $BOX_SIZE || exit 1

# Insertar moléculas
echo "📥 Insertando $NMOL moléculas..."
gmx insert-molecules -ci $PDB_INPUT -nmol $NMOL -f sistem_box.gro -o sistem.gro || exit 1

# Minimización en vacío
echo "⚙️ Minimización en vacío..."
gmx grompp -p $TOP_FILE -f $MDP_MINIMIZATION -c sistem.gro -o min_vac.tpr -r sistem.gro || exit 1
gmx mdrun -deffnm min_vac -v || exit 1

# Solvatación
echo "💧 Solvatando..."
gmx solvate -cp min_vac.gro -cs $WATER -o solvate.gro -p $TOP_FILE || exit 1

# Agregar iones para neutralizar carga
echo "🔬 Preparando para añadir iones..."
gmx grompp -f minimization.mdp -c solvate.gro -p $TOP_FILE -o ions.tpr -maxwarn 1

read -p "🔹 ¿Cuántos iones de sodio (Na⁺) deseas agregar? " NUM_NA
read -p "🔹 ¿Cuántos iones de cloro (Cl⁻) deseas agregar? " NUM_CL

echo "⚡ Añadiendo $NUM_NA Na⁺ y $NUM_CL Cl⁻ al sistema..."
echo "W" | gmx genion -s ions.tpr -o solv_ions.gro -p $TOP_FILE -pname NA -nname CL -np $NUM_NA -nn $NUM_CL

# Minimización post-solvatación
echo "🔬 Minimización post-solvatación..."
gmx grompp -p $TOP_FILE -f $MDP_MINIMIZATION -c solv_ions.gro -o min.tpr -r solv_ions.gro || exit 1
gmx mdrun -deffnm min -v || exit 1

# Equilibración
echo "🧊 Equilibración NPT..."
gmx grompp -p $TOP_FILE -f $MDP_EQUILIBRATION -c min.gro -o equi_npt.tpr -r solv_ions.gro -maxwarn 1 || exit 1
gmx mdrun -deffnm equi_npt -v || exit 1


# Producción
echo "🏃 Preparando dinámica de producción..."
gmx grompp -p $TOP_FILE -f $MDP_DYNAMIC -c equi_npt.gro -o run.tpr -maxwarn 1 || exit 1
echo "✅ Archivo run.tpr generado correctamente. Ejecuta la producción manualmente con nohup."
exit 0

# Pregunta si desea correr con nohup
read -p "¿Deseas ejecutar la producción con nohup (sí/no)? " RESP
if [[ "$RESP" == "sí" || "$RESP" == "s" ]]; then
    nohup gmx mdrun -deffnm run -v > run.log 2>&1 &
    echo "🟢 Simulación corriendo en segundo plano. Revisa con: tail -f run.log"
else
    gmx mdrun -deffnm run -v
fi
