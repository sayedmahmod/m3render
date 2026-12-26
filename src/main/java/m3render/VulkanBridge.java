package m3render;

import java.nio.LongBuffer;

import org.lwjgl.PointerBuffer;
import org.lwjgl.system.MemoryStack;
import org.lwjgl.vulkan.EXTMetalObjects;
import org.lwjgl.vulkan.VK10;
import org.lwjgl.vulkan.VK12;
import org.lwjgl.vulkan.VkDevice;
import org.lwjgl.vulkan.VkExportMetalDeviceInfoEXT;
import org.lwjgl.vulkan.VkExportMetalObjectCreateInfoEXT;
import org.lwjgl.vulkan.VkExportMetalObjectsInfoEXT;
import org.lwjgl.vulkan.VkExportMetalSharedEventInfoEXT;
import org.lwjgl.vulkan.VkExportMetalTextureInfoEXT;
import org.lwjgl.vulkan.VkSemaphoreCreateInfo;
import org.lwjgl.vulkan.VkSemaphoreTypeCreateInfo;

import com.mojang.blaze3d.systems.RenderSystem;
import com.mojang.renderpearl.api.textures.GpuTexture;
import com.mojang.renderpearl.backend.vulkan.VulkanCommandEncoder;
import com.mojang.renderpearl.backend.vulkan.VulkanDevice;
import com.mojang.renderpearl.backend.vulkan.VulkanGpuTexture;
import com.mojang.renderpearl.frontend.FrontendGpuDevice;

import m3render.mixin.FrontendGpuDeviceAccessor;

/**
 * The way from Minecraft's Vulkan backend to Metal and back.
 *
 * <p>On a Mac the game's Vulkan runs on MoltenVK, so every image already is an
 * {@code MTLTexture}. {@code VK_EXT_metal_objects} hands those out, and the
 * Metal passes read and write the game's own textures without a copy through
 * the CPU or a shared surface.
 *
 * <p>Order is kept by one timeline semaphore that both sides see: the game's
 * queue signals it once the world is drawn, Metal waits for that, does its work
 * and signals the next value, and the game's queue waits for that before it
 * goes on with the hand and the menus. The CPU never waits for either.
 */
public final class VulkanBridge {
    /** VK_EXT_metal_objects, switched on by VulkanFeatureSetsMixin. */
    public static final String EXTENSION = "VK_EXT_metal_objects";
    private static final long ALL_COMMANDS = 65536L;

    private static VulkanDevice device;
    private static long semaphore;
    private static long value;
    private static long metalDevice;
    private static long sharedEvent;

    private VulkanBridge() {
    }

    /** Finds the game's device and shares a semaphore with it; throws with the reason if that fails. */
    static void init() {
        if (!(RenderSystem.getDevice() instanceof FrontendGpuDevice frontend)
            || !(((FrontendGpuDeviceAccessor) frontend).m3render$backend() instanceof VulkanDevice vulkan)) {
            throw new IllegalStateException(
                "Set Graphics API to \"Prefer Vulkan\" in the video settings, then restart the game.");
        }
        VkDevice vk = vulkan.vkDevice();
        if (!vk.getCapabilities().VK_EXT_metal_objects) {
            throw new IllegalStateException("this Vulkan driver has no " + EXTENSION);
        }
        try (MemoryStack stack = MemoryStack.stackPush()) {
            VkExportMetalObjectCreateInfoEXT export = VkExportMetalObjectCreateInfoEXT.calloc(stack).sType$Default()
                .exportObjectType(EXTMetalObjects.VK_EXPORT_METAL_OBJECT_TYPE_METAL_SHARED_EVENT_BIT_EXT);
            VkSemaphoreTypeCreateInfo type = VkSemaphoreTypeCreateInfo.calloc(stack).sType$Default()
                .pNext(export.address())
                .semaphoreType(VK12.VK_SEMAPHORE_TYPE_TIMELINE)
                .initialValue(0L);
            VkSemaphoreCreateInfo info = VkSemaphoreCreateInfo.calloc(stack).sType$Default().pNext(type.address());
            LongBuffer out = stack.mallocLong(1);
            int result = VK10.vkCreateSemaphore(vk, info, null, out);
            if (result != VK10.VK_SUCCESS) {
                throw new IllegalStateException("vkCreateSemaphore: " + result);
            }
            semaphore = out.get(0);

            VkExportMetalSharedEventInfoEXT event = VkExportMetalSharedEventInfoEXT.calloc(stack).sType$Default()
                .semaphore(semaphore);
            VkExportMetalDeviceInfoEXT metal = VkExportMetalDeviceInfoEXT.calloc(stack).sType$Default()
                .pNext(event.address());
            VkExportMetalObjectsInfoEXT objects = VkExportMetalObjectsInfoEXT.calloc(stack).sType$Default()
                .pNext(metal.address());
            EXTMetalObjects.vkExportMetalObjectsEXT(vk, objects);
            metalDevice = metal.mtlDevice();
            sharedEvent = event.mtlSharedEvent();
        }
        if (metalDevice == 0L || sharedEvent == 0L) {
            throw new IllegalStateException("Vulkan did not hand out its Metal device");
        }
        device = vulkan;
    }

    /** The {@code id<MTLDevice>} the game renders with. */
    static long metalDevice() {
        return metalDevice;
    }

    /** The {@code id<MTLSharedEvent>} behind the shared semaphore. */
    static long sharedEvent() {
        return sharedEvent;
    }

    /** The {@code id<MTLTexture>} behind one of the game's textures, or 0. */
    static long metalTexture(GpuTexture texture) {
        if (device == null || !(texture instanceof VulkanGpuTexture vulkan) || vulkan.isClosed()) {
            return 0L;
        }
        try (MemoryStack stack = MemoryStack.stackPush()) {
            VkExportMetalTextureInfoEXT info = VkExportMetalTextureInfoEXT.calloc(stack).sType$Default()
                .image(vulkan.vkImage())
                .plane(VK10.VK_IMAGE_ASPECT_COLOR_BIT);
            VkExportMetalObjectsInfoEXT objects = VkExportMetalObjectsInfoEXT.calloc(stack).sType$Default()
                .pNext(info.address());
            EXTMetalObjects.vkExportMetalObjectsEXT(device.vkDevice(), objects);
            return info.mtlTexture();
        }
    }

    /** Ends the game's work so far with a signal; returns the value Metal has to wait for. */
    static long handOver() {
        encoder().signalSemaphore(semaphore, ++value, ALL_COMMANDS);
        return value;
    }

    /** The value Metal signals when it is done with the work after {@link #handOver}. */
    static long returnValue() {
        return value + 1;
    }

    /** Lets the game's next commands wait for Metal's signal. Only when Metal really sent its work. */
    static void takeBack() {
        encoder().waitSemaphore(semaphore, ++value, ALL_COMMANDS);
    }

    private static VulkanCommandEncoder encoder() {
        return device.createCommandEncoder();
    }
}
