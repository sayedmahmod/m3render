package m3render;

import java.util.ArrayList;
import java.util.List;

import net.minecraft.client.Minecraft;
import net.minecraft.world.entity.Entity;
import net.minecraft.world.phys.AABB;

/**
 * Shadow casters for everything that moves, as a list of ellipsoids.
 *
 * <p>This replaces an earlier per-frame voxel volume. That approach uploaded
 * nearly a megabyte every frame, quantised a cow down to a handful of voxels,
 * and needed a thirty step march to find a handful of bodies. Mobs are
 * ellipsoid-shaped to begin with, so intersecting the sun ray against the
 * ellipsoids directly is exact, costs no upload, and gives a soft edge for free
 * from the chord length through the body.
 */
public final class EntityShadows {
    /** Ellipsoids handed to the shader. */
    public static final int MAX = 16;
    /** Floats per caster: centre xyz then radii xyz. */
    public static final int STRIDE = 6;

    private final float[] data = new float[MAX * STRIDE];
    private int count;

    public float[] data() {
        return data;
    }

    public int count() {
        return count;
    }

    public String stats() {
        return "casters=" + count + "/" + MAX;
    }

    public void update(Minecraft client, double camX, double camY, double camZ) {
        count = 0;
        if (client.level == null || client.player == null) {
            return;
        }
        // Beyond this the shadow is a couple of pixels and not worth a slot.
        final double range = 40.0;
        AABB search = client.player.getBoundingBox().inflate(range);

        // The local player is excluded from getEntities and is not drawn in
        // first person, but it still has to throw a shadow.
        add(client.player.getBoundingBox());

        List<Entity> nearby = new ArrayList<>();
        for (Entity entity : client.level.getEntities(client.player, search)) {
            if (!entity.isAlive() || entity.isSpectator() || entity.isInvisible()) {
                continue;
            }
            AABB box = entity.getBoundingBox();
            if (box.getXsize() < 0.2 || box.getYsize() < 0.2) {
                continue;
            }
            nearby.add(entity);
        }
        // Nearest first, so a crowd does not push the mob at your feet out.
        nearby.sort((a, b) -> Double.compare(
            a.distanceToSqr(camX, camY, camZ),
            b.distanceToSqr(camX, camY, camZ)));
        for (Entity entity : nearby) {
            if (count >= MAX) {
                break;
            }
            add(entity.getBoundingBox());
        }
    }

    private void add(AABB box) {
        if (count >= MAX) {
            return;
        }
        int base = count * STRIDE;
        data[base] = (float) ((box.minX + box.maxX) * 0.5);
        data[base + 1] = (float) ((box.minY + box.maxY) * 0.5);
        data[base + 2] = (float) ((box.minZ + box.maxZ) * 0.5);
        // The hitbox is a tight box around the body; an ellipsoid inscribed in
        // it is thinner than the mob looks, so widen it a little.
        data[base + 3] = (float) Math.max(box.getXsize() * 0.5 * 1.25, 0.15);
        data[base + 4] = (float) Math.max(box.getYsize() * 0.5 * 1.05, 0.15);
        data[base + 5] = (float) Math.max(box.getZsize() * 0.5 * 1.25, 0.15);
        count++;
    }
}
