import os
import sys
import rasterio
import datetime
import shutil

def process_raster(file_path):
    try:
        with rasterio.open(file_path) as src:
            # Extract basic metadata
            width = src.width
            height = src.height
            bounds = src.bounds
            
            # Extract statistics for the first band
            band1 = src.read(1)
            stats = {
                "min": band1.min(),
                "max": band1.max(),
                "mean": band1.mean()
            }

            print(f"Validated {file_path}: {width}x{height}, Stats: {stats}")

            # Define organization logic (using current date for storage)
            now = datetime.datetime.now()
            target_dir = os.path.join(
                os.path.expanduser("~"), 
                "project-satellite-pipeline/archive",
                now.strftime("%Y/%m/%d")
            )
            
            os.makedirs(target_dir, exist_ok=True)
            dest_path = os.path.join(target_dir, os.path.basename(file_path))
            
            # Move file from processing to archive
            shutil.move(file_path, dest_path)
            print(f"Moved to: {dest_path}")

    except Exception as e:
        print(f"Error processing {file_path}: {e}")
        sys.exit(1)

if __name__ == "__main__":
    if len(sys.argv) > 1:
        process_raster(sys.argv[1])