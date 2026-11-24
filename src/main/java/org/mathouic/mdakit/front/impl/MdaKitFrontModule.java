package org.mathouic.mdakit.front.impl;

import org.mathouic.mdakit.front.api.IMdaKitFrontPeerModule;
import org.modelio.api.module.AbstractJavaModule;
import org.modelio.api.module.context.IModuleContext;
import org.modelio.api.module.context.log.ILogService;
import org.modelio.api.module.lifecycle.IModuleLifeCycleHandler;
import org.modelio.api.module.parameter.IParameterEditionModel;

/**
 * Point d'entrée du module MdaKitFrontMathouic (déclaré dans module.xml).
 */
public class MdaKitFrontModule extends AbstractJavaModule {

    public static final String MODULE_NAME = "MdaKitFrontMathouic";

    private static MdaKitFrontModule instance;

    private final IMdaKitFrontPeerModule peerModule;

    private final MdaKitFrontLifeCycleHandler lifeCycleHandler;

    /**
     * Construit le module. Appelé par Modelio uniquement (installation, sélection ou démarrage).
     * @param moduleContext contexte du module, donnant accès aux services Modelio.
     */
    public MdaKitFrontModule(IModuleContext moduleContext) {
        super(moduleContext);
        MdaKitFrontModule.instance = this;
        this.lifeCycleHandler = new MdaKitFrontLifeCycleHandler(this);
        this.peerModule = new MdaKitFrontPeerModule(this, moduleContext.getPeerConfiguration());
    }

    public static MdaKitFrontModule getInstance() {
        return instance;
    }

    @Override
    public IMdaKitFrontPeerModule getPeerModule() {
        return this.peerModule;
    }

    @Override
    public IModuleLifeCycleHandler getLifeCycleHandler() {
        return this.lifeCycleHandler;
    }

    @Override
    public void init() {
        super.init();
        ILogService logService = this.getModuleContext().getLogService();
        logService.info(MODULE_NAME + " initialised !");
    }

    @Override
    public void uninit() {
        super.uninit();
    }

    @Override
    public IParameterEditionModel getParametersEditionModel() {
        if (this.parameterEditionModel == null) {
            this.parameterEditionModel = super.getParametersEditionModel();
        }
        return this.parameterEditionModel;
    }

    @Override
    public String getModuleImagePath() {
        return "/res/icons/MdaKitFrontGroup_16.png";
    }

}
