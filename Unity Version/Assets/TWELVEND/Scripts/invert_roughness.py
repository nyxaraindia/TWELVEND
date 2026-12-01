
from PIL import Image
from pathlib import Path

texture_folder = Path("../Textures/black_slate")

input_file = texture_folder / "black-slate-floor_2k_smoothness.png"
output_file = texture_folder / "black-slate-floor_2k_metallic_smoothness.png"

# Load the smoothness image as grayscale
smoothness = Image.open(input_file).convert("L")

# Create a black RGB image (non-metallic)
metallic = Image.new("RGB", smoothness.size, (0, 0, 0))

# Store smoothness in the alpha channel
metallic.putalpha(smoothness)

# Save the combined texture
metallic.save(output_file)

print("Metallic and smoothness texture created successfully!")

