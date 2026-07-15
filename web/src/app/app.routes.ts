import { Routes } from '@angular/router';
import { authGuard } from './core/guards/auth.guard';

export const routes: Routes = [
  { path: '', redirectTo: 'dashboard', pathMatch: 'full' },
  {
    path: 'login',
    loadComponent: () => import('./features/login/login.component').then(m => m.LoginComponent),
  },
  {
    path: '',
    canActivate: [authGuard],
    children: [
      {
        path: 'dashboard',
        loadComponent: () =>
          import('./features/dashboard/dashboard.component').then(m => m.DashboardComponent),
      },
      {
        path: 'parcels',
        loadComponent: () =>
          import('./features/parcels/parcel-list/parcel-list.component').then(
            m => m.ParcelListComponent,
          ),
      },
      {
        path: 'parcels/:id',
        loadComponent: () =>
          import('./features/parcels/parcel-detail/parcel-detail.component').then(
            m => m.ParcelDetailComponent,
          ),
      },
      {
        path: 'routes',
        loadComponent: () =>
          import('./features/routes/route-list.component').then(m => m.RouteListComponent),
      },
      {
        path: 'conversations',
        loadComponent: () =>
          import('./features/chat/chat.component').then(m => m.ChatComponent),
      },
      { path: 'chat', redirectTo: 'conversations', pathMatch: 'full' },
      {
        path: 'track/:id',
        loadComponent: () =>
          import('./features/track/track.component').then(m => m.TrackComponent),
      },
      {
        path: 'profile',
        loadComponent: () =>
          import('./features/profile/profile.component').then(m => m.ProfileComponent),
      },
    ],
  },
  { path: '**', redirectTo: 'dashboard' },
];
