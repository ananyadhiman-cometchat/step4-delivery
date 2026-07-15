import { ApplicationConfig, provideBrowserGlobalErrorListeners, APP_INITIALIZER } from '@angular/core';
import { provideRouter } from '@angular/router';
import { provideHttpClient, withInterceptors } from '@angular/common/http';
import { routes } from './app.routes';
import { authInterceptor } from './core/interceptors/auth.interceptor';
import { UIKitSettingsBuilder, CometChatUIKit } from '@cometchat/chat-uikit-angular';
import { environment } from '../environments/environment';

function initCometChat(): () => Promise<void> {
  return async () => {
    const { appId, region } = environment.cometchat;
    const settings = new UIKitSettingsBuilder()
      .setAppId(appId)
      .setRegion(region)
      .subscribePresenceForAllUsers()
      .setCallingEnabled(true)
      .build();
    try {
      await (CometChatUIKit.init(settings) ?? Promise.resolve());
      // Re-login on page reload if kit session is gone but we have a stored token
      const ccUser = await CometChatUIKit.getLoggedinUser();
      if (!ccUser) {
        const ccToken =
          typeof localStorage !== 'undefined' ? localStorage.getItem('del_cc_token') : null;
        if (ccToken) {
          await CometChatUIKit.loginWithAuthToken(ccToken).catch(e =>
            console.warn('[CometChat] re-login error', e),
          );
        }
      }
    } catch (err) {
      console.warn('[CometChat] init error', err);
    }
  };
}

export const appConfig: ApplicationConfig = {
  providers: [
    provideBrowserGlobalErrorListeners(),
    provideRouter(routes),
    provideHttpClient(withInterceptors([authInterceptor])),
    { provide: APP_INITIALIZER, useFactory: initCometChat, multi: true },
  ],
};
