# Changelog

## 1.1.1 (2026-12-26)

For Minecraft 26.4.1, 26.4 and 26.3.

- Fixed white slivers and black dashes between the blocks of a dirt path. The carved surfaces of neighbouring blocks did not meet, so the background showed through the gaps. Minecraft 1.21.4 was not affected.

## 1.1.0 (2026-12-26)

M3 Render now runs on Minecraft 26.4.1, 26.4 and 26.3. There is one file for 26.4 and 26.4.1 and one for 26.3. The file for 1.21.4 is still version 1.0.0.

- **Runs on Minecraft's new Vulkan renderer.** Minecraft and M3 Render share their textures on the GPU, so no picture is copied between them and the CPU never waits for the hand-over. The lighting, sky, water and explosions are the same as on 1.21.4.
- *Graphics API: Default* picks Vulkan on the Mac while M3 Render is installed. *Prefer Vulkan* works too.
- If the game runs on OpenGL, M3 Render stays off and shows a message with the reason when you join a world.
- Works with and without Sodium.

What you need: Java 25, Fabric Loader 0.20.0 or newer, and Fabric API for your Minecraft version. The Minecraft Launcher brings the right Java itself.

Good to know:

- Turn *Improved Transparency* off in the video settings.
- M3 Render has not been tested together with Iris on these versions yet.
- Make a backup before you open an older world. Minecraft converts it, and it does not open in 1.21.4 afterwards.

## 1.0.0 (2026-12-26)

First release, for Minecraft 1.21.4.
