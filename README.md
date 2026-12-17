# Kall-WaterLine-Oc

### Introduction

This project aims to automate the creation of increasingly more purified water in Minecraft's GregTech: New Horizons (2.9.2) modpack using the OpenComputers mod and Lua programming language. 

### Quick Notes

This implementation of the project aims to make use of the ~~cheapest~~ cheaper components of both OpenComputers and AppliedEnergistics2 to input ingredients, to let you get up and running with the lowest tier and cost items. For this, inputs of water (both base water and reused target water) come in through dual interfaces for infinite throughput. On the other hand, catalysts come in through transposers at least IV+ tier to allow a 1-step input, to lower the time spent in synchronous component calls.

## Hardware setup

Before getting into the code setup, you will need to to set up all the infrastructure required for this project. You will need at least a tier 2 OpenComputer computer, ideally Tier 3 or a server to enjoy extra features like graphical display and wireless HUD. You will also need an AppliedEnergistics 2 subnet with storage for all 8 water grades. The following setup assumes that you have reserved a 3x3 chunk space to allow each machine and its infrastructure to occupy 1 chunk. This allows the OpenComputer cables to maintain a reasonnable length.

## Water Line.

The Water Line is an 8-step process in which each machine takes in 1000L water of a lower purity grade per parallel operation, as well as a certain amount of catalyst per cycle to have a chance at obtaining 900L (scales with parallels) of a higher grade water along with some byproducts. Byproducts are yours to deal with. Failure of the operation will return some amounts of lower purity waters.

It is also highly recommended, if not mandatory to add about 90L of the targeted water to the machine to gain an additive 15% chance at success. It is also advised to build the infrastructure linked to the catalyst of each step in the same chunk as the machine, and to avoid relying on the same AppliedEnergistics 2 subnet that stores the waters in the making of the catalyst to ensure a consistent state for the water storage.

### Water Purification Plant

This is the heart of the entire operation. It will sync every other unit to a 2 minute cycle. A unit turning on in the middle of a cycle will wait for the next one to begin work. It is advised to place it at the center of the reserved space. The OpenComputer computer or server will be placed in the same chunk.
You will also need to connect 2 adapters in this chunk to the computer, first of which will link to the controller of the Water Purification Plant.
You then need to create an Applied Energistics 2 subnet, with storage for at least all 8 grades of water, each of which should have dedicated space on a filtered fluid storage cell. Connect the second adapter to the controller of this subnet. 

Because the waters used come in through dual interfaces, you will need to make patters for both the base waters and reused waters. We will not expect any return on those recipes because they are rng-based which will hang a recipe on each failure, as such, place a Fake Crafting Card on each interface. To avoid confusion between reused and base waters, we use something different as the output of the reused water. Galacticraft's rockets work quite well since they have 8 tiers as well. **Make sure to select the rocket of the same tier that has no storage**.

### Clarification

This unit takes in normal water, and 1 activated carbon filter as a catalyst to create Clarified water (Grade 1). The outputs are not recyclable. As was stated earlier, base water and reused water come in through dual interface patterns, and catalysts come in through transposers. Though, the program will assume you have infinite water and will not check for it. Transposers need to be ajadent to the input bus/hatch they will push into, and need a storage they can read and pull from (check OpenComputer documentation for compatibility), one that can contain at least all the catalyst needed for a cycle. Finally, connect an adapter linked to the reused water input hatch to the computer to confirm the contents of the hatch as well as an adapter linked to the controller of the Water Clarifier Purification
 Unit.

### Ozonation

This unit takes Clarified Water (Grade 1), and 128,000L Ozone as a catalyst to make Ozonated Water (Grade 2). Again, the base and reused waters come in through dual interfaces fluid patterns, and the catalyst through a transposer adjacent to an input hatch. Have a tank containing the ozone adjacent to the transposer. Finally, connect adapters linked to both water input hatches to the computers and another adapter linked to the controller of the Ozonation Purification Unit. The outputs are not recycled

### Flocculation

This unit takes Ozonated Water (Grade 2), and 100,000L Polyaluminum Chloride as a catalyst to make Flocculated Water (Grade 3). The setup steps are the same as for Ozonation. The inputs are recyclable but the program will not take care of that as a passive line in the same chunk will work just fine.

### pH Neutralization
This unit takes Flocculated Water (Grade 3) and Sodium Hydroxyde as well as Hydrochloric acid as catalysts to make pH Neutralized Water (Grade 4). The setup remains the same, and there are no ouputs to recycle. Though, this unit differs from previous ones in that it requires a fluctuating supply of both catalysts. Up to 250 Sodium Hydroxyde or 2,500L of Hydrochloric Acid may be used in the recipe, but only after the start of the work. 

## Code Setup

### Configuration

To configure the program, we will need and Analyzer *specifically the one from OpenComputer*. Launch the makeConfig.lua file if a config.lua does not exist. Now open the config.lua file. and exit the screen's GUI. With the analyzer in hand, pressing CTRL+Shift+Right-click will copy the address of a component such as a transposer or adapter.
This step is painfully slow but you will need to go back and forth between the computer and each unit, as well as the plant and AppliedEnergistics controller. Setting up a server with a terminal instead helps make this faster. You will copy the address of the adapter linked to the controller, the transposers(s) moving the catalyst(s) and the adapters linked to the input hatches and paste each address into the configuration objects of each unit in between quotes. Pay attention to the names of each variables and make sure not to mix up addresses.


## Special Thanks

Special thanks to WillShaper, Sixxo and mms__go for their contribution. Some parts of the code were inspired by their forks of the more popular implementation of a water line as well as their input during the architecturing of the project

# Markdown syntax guide

## Headers

# This is a Heading h1
## This is a Heading h2
###### This is a Heading h6

## Emphasis

*This text will be italic*  
_This will also be italic_

**This text will be bold**  
__This will also be bold__

_You **can** combine them_

## Lists

### Unordered

* Item 1
* Item 2
* Item 2a
* Item 2b
    * Item 3a
    * Item 3b

### Ordered

1. Item 1
2. Item 2
3. Item 3
    1. Item 3a
    2. Item 3b

## Images

![This is an alt text.](/image/Markdown-mark.svg "This is a sample image.")

## Links

You may be using [Markdown Live Preview](https://markdownlivepreview.com/).

## Blockquotes

> Markdown is a lightweight markup language with plain-text-formatting syntax, created in 2004 by John Gruber with Aaron Swartz.
>
>> Markdown is often used to format readme files, for writing messages in online discussion forums, and to create rich text using a plain text editor.

## Tables

| Left columns  | Right columns |
| ------------- |:-------------:|
| left foo      | right foo     |
| left bar      | right bar     |
| left baz      | right baz     |

## Blocks of code

```
let message = 'Hello world';
alert(message);
```

## Mermaid diagrams
```mermaid
graph TD
  A[Start] --> B{Decision}
  B -->|Yes| C[Finish]
  B -->|No| D[Alternate]
```

## Inline code

This web site is using `markedjs/marked`.
