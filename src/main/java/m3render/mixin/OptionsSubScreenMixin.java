package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import m3render.gui.M3ShaderOptionsScreen;
import net.minecraft.client.gui.components.Button;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.client.gui.screens.options.OptionsSubScreen;
import net.minecraft.client.gui.screens.options.VideoSettingsScreen;
import net.minecraft.network.chat.Component;

@Mixin(OptionsSubScreen.class)
public abstract class OptionsSubScreenMixin extends Screen {
    protected OptionsSubScreenMixin(Component title) {
        super(title);
    }

    @Inject(method = "init", at = @At("RETURN"))
    private void m3render$addShadersButton(CallbackInfo info) {
        if (!((Object) this instanceof VideoSettingsScreen)) {
            return;
        }
        this.addRenderableWidget(Button.builder(Component.literal("Metal Shaders..."), button -> {
            this.minecraft.gui.setScreen(new M3ShaderOptionsScreen(this));
        }).bounds(this.width / 2 - 155, this.height - 51, 150, 20).build());
    }
}
