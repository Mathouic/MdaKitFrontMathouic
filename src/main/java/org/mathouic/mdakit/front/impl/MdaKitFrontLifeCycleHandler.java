package org.mathouic.mdakit.front.impl;

import java.util.Map;

import org.modelio.api.module.context.log.ILogService;
import org.modelio.api.module.lifecycle.DefaultModuleLifeCycleHandler;
import org.modelio.api.module.lifecycle.ModuleException;
import org.modelio.vbasic.version.Version;

/**
 * Gestionnaire du cycle de vie du module MdaKitFrontMathouic.
 */
public class MdaKitFrontLifeCycleHandler extends DefaultModuleLifeCycleHandler {

    public MdaKitFrontLifeCycleHandler(MdaKitFrontModule module) {
        super(module);
    }

    @Override
    public boolean start() throws ModuleException {
        Version moduleVersion = this.module.getVersion();
        ILogService logService = this.module.getModuleContext().getLogService();
        logService.info("Start of " + this.module.getName() + " " + moduleVersion);
        return super.start();
    }

    @Override
    public void stop() throws ModuleException {
        super.stop();
    }

    public static boolean install(String modelioPath, String mdaPath) throws ModuleException {
        return DefaultModuleLifeCycleHandler.install(modelioPath, mdaPath);
    }

    @Override
    public boolean select() throws ModuleException {
        return super.select();
    }

    @Override
    public void unselect() throws ModuleException {
        super.unselect();
    }

    @Override
    public void upgrade(Version oldVersion, Map<String, String> oldParameters) throws ModuleException {
        super.upgrade(oldVersion, oldParameters);
    }
}
