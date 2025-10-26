# Canvas Templates for 3D Sprites

The PrototypeSprite3D addon includes a comprehensive set of pre-configured canvas templates designed to streamline the creation of  sprites and textures for 3D game objects. 

## Canvas Sizing Strategy

- **Small details**: 256×256, 512×512 (UI elements, small props)
- **Standard objects**: 1024×1024, 1024×2048 (furniture, characters)
- **Large surfaces**: 2048×2048, 4096×4096 (walls, floors, buildings)
- **Wide elements**: 2048×1024, 4096×1024 (vehicles, landscapes)
- **Tall elements**: 1024×2048, 2048×4096 (doors, characters, columns)

## Aspect Ratio Guidelines

- **Square (1:1)**: Balanced objects, furniture, portraits
- **Portrait (1:2, 1:4)**: Tall objects, characters, doors, columns
- **Landscape (2:1, 4:1)**: Wide objects, vehicles, UI elements, terrain
- **Custom ratios**: Sprite sheet grids (2×4, 3×2, 4×4 for animations)

## Canvas Categories

### **Architecture & Building**
- **🏠 room_building/** - Walls, floors, doors, windows, stairs, utilities
- **🌍 world_building/** - Houses, vehicles, trees, terrain, outdoor elements

### **Characters & Animation**
- **👥 characters/** - People, animals, NPCs, fantasy creatures
- **🎬 animations/** - Sprite sheets, walk cycles, combat animations

### **Objects & Props**
- **🪑 furniture/** - Tables, chairs, beds, storage, all furniture types 
- **📦 props/** - Books, electronics, decorations, tools, small items 

### **Specialized Elements**
- ** ui_interface/** - Menus, buttons, HUD elements, signs 
- ** weather_atmospheric/** - Clouds, fire, smoke, rain, atmospheric effects 
- ** mechanical_industrial/** - Gears, machinery, tools, sci-fi technology 
- ** ground_surfaces/** - Grass, stone, wood, metal, natural textures 
- ** magical_fantasy/** - Crystals, spells, runes, portals, artifacts 
- ** vehicle_parts/** - Wheels, engines, ship parts, vehicle interiors 
- ** decorative_artistic/** - Patterns, flags, sculptures, cultural designs 
- ** historical_archaeological/** - Ruins, pottery, tombs, classical architecture 


---

*All canvases are optimized for 3D game development with consistent power-of-2 dimensions and logical aspect ratios for maximum GPU compatibility and performance.*