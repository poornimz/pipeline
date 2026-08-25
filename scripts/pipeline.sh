#!/bin/bash

# Configuration
IN_DIR="$HOME/project-satellite-pipeline/incoming"
PROC_DIR="$HOME/project-satellite-pipeline/processing"
LOG_FILE="$HOME/project-satellite-pipeline/logs/pipeline.log"
PYTHON_SCRIPT="$HOME/project-satellite-pipeline/scripts/processor.py"

# Ensure directories exist
mkdir -p "$PROC_DIR"

echo "[$(date)] Pipeline started..." >> "$LOG_FILE"

# 1. Loop through all .tif files in the incoming folder
for file in "$IN_DIR"/*.tif; do
    # Check if files exist to avoid errors with empty directories
    [ -e "$file" ] || continue
    
    filename=$(basename "$file")
    echo "Processing: $filename" >> "$LOG_FILE"

    # 2. GDAL Preprocessing: Reproject to WGS84 (EPSG:4326) 
    # and Clip to a specific bounding box (example: [min_lon min_lat max_lon max_lat])
    # -t_srs: target spatial reference, -te: target extent
    gdalwarp -t_srs EPSG:4326 \
             -overwrite \
             "$file" "$PROC_DIR/$filename" >> "$LOG_FILE" 2>&1

    # 3. Trigger Python for Metadata Validation and Organization
    # We pass the path of the processed file to Python
    python3 "$PYTHON_SCRIPT" "$PROC_DIR/$filename"

    # 4. Clean up the original file from incoming
    rm "$file"
done

echo "[$(date)] Pipeline finished." >> "$LOG_FILE"