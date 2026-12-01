
from PIL import Image
from pathlib import Path

texture_folder = Path("../Textures/Marble001-white")

input_file = texture_folder / "Marble001_2K-JPG_Roughness.jpg"
smoothness_file = texture_folder / "Marble001_2K-JPG_Smoothness.png"
output_file = texture_folder / "Marble001_2K-JPG_Metallic_Smoothness.png"

# Convert roughness into smoothness
roughness = Image.open(input_file).convert("L")
smoothness = Image.eval(roughness, lambda pixel: 255 - pixel)

# Create a non-metallic RGB image
metallic = Image.new("RGB", smoothness.size, (0, 0, 0))

# Store smoothness in the alpha channel
metallic.putalpha(smoothness)

# Save the packed texture
metallic.save(output_file)

print("Marble smoothness texture created successfully!")
