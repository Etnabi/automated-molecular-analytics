import sys
import matplotlib.pyplot as plt
import numpy as np
import seaborn as sns  # For cuter styles and palettes

# Set a cute and modern style
sns.set_theme(style="whitegrid")

# Define an ultra-cute pastel custom palette
COLORS = [
    "#F8C8DC",  # soft pink
    "#B5D0FF",  # pastel blue
    "#E6CCFF",  # pastel lavender
    "#FFDEB4",  # peach yellow
    "#D5F4E6",  # mint green
    "#FFD1DC",  # pink lemonade
    "#D6C1E5",  # muted lilac
    "#F9E2AE"   # pastel butter
]

# Optional: rename labels for plot legend
RENAME_LABELS = {
    "rmsd.xvg": "rmsd.xvg - RMSD - Estructura",
    "gyrate.xvg": "gyrate.xvg - Radio de giro",
    "sasa.xvg": "sasa.xvg - Área solvente",
    "pairdist.xvg": "pairdist.xvg - Distancia entre extremos",
}

def read_data(file_path):
    """
    Reads data from a file and returns time, value, xlabel, and ylabel.
    Assumes two-column data and optional metadata in '@' or '#' lines.
    """
    time = []
    value = []
    xlabel = 'Tiempo (ns)'
    ylabel = 'Valor medido'
    xunit = 'ns'

    with open(file_path, 'r') as f:
        for line in f:
            if line.startswith('@'):
                if 'xaxis  label' in line:
                    xlabel = line.split('"')[1]
                    if 'ps' in xlabel:
                        xunit = 'ps'
                elif 'yaxis  label' in line:
                    ylabel = line.split('"')[1]
                continue
            if line.startswith('#') or not line.strip():
                continue
            try:
                columns = line.split()
                time_value = float(columns[0])
                if xunit == 'ps':
                    time_value /= 1000.0
                    xlabel = xlabel.replace('ps', 'ns')
                time.append(time_value)
                value.append(float(columns[1]))
            except ValueError as e:
                print(f"Error parsing line: {line.strip()}. Error: {e}")

    return np.array(time), np.array(value), xlabel, ylabel

def plot_data(file_paths, title=None):
    """
    Plots data from multiple files with cute pastel colors and auto-generated titles.
    """
    plt.figure(figsize=(6, 6))
    x_label = 'Tiempo (ns)'
    y_label = 'Valor medido'
    inferred_titles = []

    for idx, file_path in enumerate(file_paths):
        try:
            time, value, xlabel, ylabel = read_data(file_path)
            if idx == 0:
                x_label = xlabel
                y_label = ylabel
            filename = file_path.split('/')[-1]
            label = RENAME_LABELS.get(filename, f"{filename}")
            plt.plot(time, value, label=label, color=COLORS[idx % len(COLORS)], linewidth=2)

            # Detect analysis type based on filename
            if 'rms' in filename.lower():
                inferred_titles.append("RMSD")
            elif 'gyrate' in filename.lower():
                inferred_titles.append("Radio de Giro")
            elif 'sasa' in filename.lower():
                inferred_titles.append("Área Solvente")
            elif 'pair' in filename.lower():
                inferred_titles.append("Distancia entre Pares")
            else:
                inferred_titles.append("Análisis")

        except Exception as e:
            print(f"Error loading {file_path}: {e}")
            continue

    # Determine final title
    if title:
        plot_title = title
    else:
        plot_title = " y ".join(sorted(set(inferred_titles)))

    plt.xlabel(x_label, fontsize=20)
    plt.ylabel(y_label, fontsize=20)
    plt.title(plot_title, fontsize=20)
    plt.legend(frameon=True, framealpha=0.9)
    plt.grid(True, linestyle='--', alpha=0.5)
    plt.tight_layout()

    # Save plot using title as part of filename
    safe_filename = plot_title.lower().replace(" ", "_").replace("á", "a")
    plt.savefig(f'{safe_filename}.png', dpi=300)
    plt.show()

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Uso: python plotter.py archivo1.xvg archivo2.xvg ... ['Título opcional entre comillas']")
        sys.exit(1)

    if len(sys.argv) >= 3 and not sys.argv[-1].endswith(".xvg"):
        *data_files, custom_title = sys.argv[1:]
    else:
        data_files = sys.argv[1:]
        custom_title = None

    plot_data(data_files, custom_title)
