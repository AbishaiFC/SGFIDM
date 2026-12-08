import { ApplicationConfig, provideBrowserGlobalErrorListeners, isDevMode } from '@angular/core';
import { provideRouter } from '@angular/router';
import { routes } from './app.routes';
import { provideServiceWorker } from '@angular/service-worker';
import { provideHttpClient, withInterceptors } from '@angular/common/http';
import { environment } from '../environments/environment';
import { mockApiInterceptor } from './core/data/api/mock-api.interceptor';
import { proveerRepositorios } from './core/data/providers';
import {
  provideLucideIcons,
  provideLucideConfig,
  LucideHouse,
  LucideShoppingBag,
  LucidePackage2,
  LucideMonitor,
  LucideChartNoAxesColumnIncreasing,
  LucideUsersRound,
  LucideCircleQuestionMark,
  LucideFolderX,
  LucideNetwork,
  LucidePlus,
  LucideArchive,
  LucideArrowLeft,
  LucideArrowRight,
  LucideCircleDollarSign,
  LucideScanBarcode,
  LucideCircleX,
  LucideCheck,
  LucideCircleCheck,
  LucideChevronRight,
  LucideX,
  LucidePencil,
  LucideCircleAlert,
  LucideInfo,
  LucideLink,
  LucideLock,
  LucideLogIn,
  LucideLogOut,
  LucideEllipsis,
  LucideBell,
  LucideWalletCards,
  LucideUserRound,
  LucideReceiptText,
  LucidePanelLeftClose,
  LucideSave,
  LucideSearch,
  LucideSend,
  LucideSettings2,
  LucideShield,
  LucideSkipForward,
  LucideStore,
  LucideTriangleAlert,
  LucideEye,
  LucideEyeOff,
} from '@lucide/angular';
/**
 * Configuración de la aplicación.
 *
 * Capa de datos (MVVM):
 *   View → ViewModel → Repository (HttpClient) → URL de environment
 *   Con `useMockData: true` el interceptor sirve los fixtures desde una única
 *   fuente y persiste en IndexedDB. Con `false`, las mismas peticiones van al
 *   backend real: solo se cambia `apiBaseUrl` + el flag, sin tocar vistas.
 */
export const appConfig: ApplicationConfig = {
  providers: [
    provideBrowserGlobalErrorListeners(),
    provideRouter(routes),
    provideHttpClient(withInterceptors([mockApiInterceptor])),
    provideLucideConfig({ size: 20, strokeWidth: 1.75 }),
    provideLucideIcons(
      LucideHouse, LucideShoppingBag, LucidePackage2, LucideMonitor,
      LucideChartNoAxesColumnIncreasing, LucideUsersRound, LucideCircleQuestionMark,
      LucideFolderX, LucideNetwork, LucidePlus, LucideArchive, LucideArrowLeft,
      LucideArrowRight, LucideCircleDollarSign, LucideScanBarcode, LucideCircleX,
      LucideCheck, LucideCircleCheck, LucideChevronRight, LucideX, LucidePencil,
      LucideCircleAlert, LucideInfo, LucideLink, LucideLock, LucideLogIn,
      LucideLogOut, LucideEllipsis, LucideBell, LucideWalletCards, LucideUserRound,
      LucideReceiptText, LucidePanelLeftClose, LucideSave, LucideSearch, LucideSend,
      LucideSettings2, LucideShield, LucideSkipForward, LucideStore,
      LucideTriangleAlert, LucideEye, LucideEyeOff,
    ),
    provideServiceWorker('ngsw-worker.js', {
      enabled: !isDevMode() && environment.pwaEnabled,
      registrationStrategy: 'registerWhenStable:30000',
    }),
    // Única capa de datos: repositorios HTTP + proveedores por dominio.
    ...proveerRepositorios(),
  ],
};
