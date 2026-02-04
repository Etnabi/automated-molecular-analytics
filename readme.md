# Automated Molecular Analytics Pipeline

Este proyecto demuestra un flujo de trabajo (workflow) de ingeniería de datos aplicado a la ciencia computacional. Combina la automatización de procesos mediante Bash con el análisis visual de datos usando Python.

## Componentes del Proyecto

### 1. Orquestación de Procesos (Bash)
El script `scripts/pipeline_iones.sh` automatiza la preparación y ejecución de simulaciones en GROMACS. 
* **Automatización**: Gestiona 8 etapas críticas del sistema, desde la creación de cajas hasta la producción.
* **Control de Errores**: Implementa validaciones técnicas para asegurar la integridad de cada paso.

### 2. Análisis y Visualización (Python)
El script `analysis/plotter2.py` procesa los resultados generados.
* **ETL**: Realiza limpieza de datos crudos, ignorando metadatos y normalizando unidades temporales.
* **Reporting**: Genera gráficos profesionales usando Seaborn con paletas de colores personalizadas para mejorar la legibilidad.

## Impacto
Esta solución reduce el tiempo de intervención manual en un 70%, permitiendo un análisis reproducible y escalable en entornos de Cómputo de Alto Rendimiento (HPC).
