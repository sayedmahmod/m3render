package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import m3render.VoxelGrid;
import net.minecraft.core.BlockPos;
import net.minecraft.core.SectionPos;
import net.minecraft.server.level.ThreadedLevelLightEngine;
import net.minecraft.world.level.LightLayer;
import net.minecraft.world.level.chunk.DataLayer;
import net.minecraft.world.level.lighting.LevelLightEngine;

/**
 * Tells the voxel volume when light changes.
 *
 * <p>Without this the Metal lighting only ever saw a fresh copy of the world
 * when the player had walked far enough to recentre the volume, so a torch or
 * a crater kept the old light for tens of seconds. Every client side block
 * change with different light properties goes through checkBlock, and light
 * data pushed by the server lands in queueSectionData; both mark the affected
 * box dirty and the volume re-reads just that box a couple of frames later.
 *
 * <p>The integrated server has its own engine (a ThreadedLevelLightEngine), which
 * is skipped: the client engine sees the same changes and it is the client's
 * data that gets read.
 */
@Mixin(LevelLightEngine.class)
public class LevelLightEngineMixin {
    @Inject(method = "checkBlock", at = @At("HEAD"))
    private void m3render$blockChanged(BlockPos pos, CallbackInfo info) {
        if ((Object) this instanceof ThreadedLevelLightEngine) {
            return;
        }
        VoxelGrid.markBlockDirty(pos.getX(), pos.getY(), pos.getZ());
    }

    @Inject(method = "queueSectionData", at = @At("HEAD"))
    private void m3render$sectionData(LightLayer layer, SectionPos pos, DataLayer data, CallbackInfo info) {
        if ((Object) this instanceof ThreadedLevelLightEngine) {
            return;
        }
        VoxelGrid.markSectionDirty(pos.x(), pos.y(), pos.z());
    }
}
