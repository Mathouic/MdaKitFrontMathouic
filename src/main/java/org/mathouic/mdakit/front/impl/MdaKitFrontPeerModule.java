package org.mathouic.mdakit.front.impl;

import org.mathouic.mdakit.front.api.IMdaKitFrontPeerModule;
import org.modelio.api.module.context.configuration.IModuleAPIConfiguration;
import org.modelio.vbasic.version.Version;

/**
 * Implémentation des services publics du module MdaKitFrontMathouic.
 */
public class MdaKitFrontPeerModule implements IMdaKitFrontPeerModule {

    private final MdaKitFrontModule module;

    private final IModuleAPIConfiguration peerConfiguration;

    public MdaKitFrontPeerModule(MdaKitFrontModule module, IModuleAPIConfiguration peerConfiguration) {
        this.module = module;
        this.peerConfiguration = peerConfiguration;
    }

    @Override
    public IModuleAPIConfiguration getConfiguration() {
        return this.peerConfiguration;
    }

    @Override
    public String getDescription() {
        return this.module.getDescription();
    }

    @Override
    public String getName() {
        return this.module.getName();
    }

    @Override
    public Version getVersion() {
        return this.module.getVersion();
    }

}
