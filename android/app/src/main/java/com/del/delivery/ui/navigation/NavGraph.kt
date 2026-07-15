package com.del.delivery.ui.navigation

import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Chat
import androidx.compose.material.icons.filled.Dashboard
import androidx.compose.material.icons.filled.LocalShipping
import androidx.compose.material.icons.filled.Map
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.TrackChanges
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavDestination.Companion.hierarchy
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.del.delivery.AppContainer
import com.del.delivery.data.local.SessionManager
import com.del.delivery.ui.screens.chat.ChatScreen
import com.del.delivery.ui.screens.home.HomeScreen
import com.del.delivery.ui.screens.home.HomeViewModel
import com.del.delivery.ui.screens.login.LoginScreen
import com.del.delivery.ui.screens.login.LoginViewModel
import com.del.delivery.ui.screens.parcels.ParcelDetailScreen
import com.del.delivery.ui.screens.parcels.ParcelDetailViewModel
import com.del.delivery.ui.screens.parcels.ParcelListScreen
import com.del.delivery.ui.screens.parcels.ParcelListViewModel
import com.del.delivery.ui.screens.profile.ProfileScreen
import com.del.delivery.ui.screens.profile.ProfileViewModel
import com.del.delivery.ui.screens.routes.RouteListScreen
import com.del.delivery.ui.screens.routes.RouteListViewModel
import com.del.delivery.ui.screens.track.TrackScreen
import com.del.delivery.ui.screens.track.TrackViewModel

sealed class Screen(val route: String) {
    data object Login : Screen("login")
    data object Home : Screen("home")
    data object Parcels : Screen("parcels")
    data object ParcelDetail : Screen("parcels/{parcelId}") {
        fun createRoute(parcelId: String) = "parcels/$parcelId"
    }
    data object Routes : Screen("routes")
    data object Chat : Screen("chat")
    data object Track : Screen("track")
    data object Profile : Screen("profile")
}

data class BottomNavItem(
    val screen: Screen,
    val label: String,
    val icon: ImageVector
)

fun bottomNavItemsForRole(role: String): List<BottomNavItem> {
    val home = BottomNavItem(Screen.Home, "Home", Icons.Default.Dashboard)
    val parcels = BottomNavItem(Screen.Parcels, "Parcels", Icons.Default.LocalShipping)
    val routes = BottomNavItem(Screen.Routes, "Routes", Icons.Default.Map)
    val chat = BottomNavItem(Screen.Chat, "Chat", Icons.AutoMirrored.Filled.Chat)
    val track = BottomNavItem(Screen.Track, "Track", Icons.Default.TrackChanges)
    val profile = BottomNavItem(Screen.Profile, "Profile", Icons.Default.Person)

    return when (role) {
        "admin" -> listOf(home, parcels, routes, chat, profile)
        "dispatcher" -> listOf(home, parcels, routes, chat, profile)
        "courier" -> listOf(home, parcels, chat, profile)
        "customer" -> listOf(home, track, chat, profile)
        else -> listOf(home, chat, profile)
    }
}

@Composable
fun AppNavHost(
    container: AppContainer,
    sessionManager: SessionManager
) {
    val rootNavController = rememberNavController()
    val startDestination = if (sessionManager.isLoggedIn) Screen.Home.route else Screen.Login.route

    NavHost(navController = rootNavController, startDestination = startDestination) {
        composable(Screen.Login.route) {
            val vm: LoginViewModel = viewModel(
                factory = LoginViewModel.Factory(container.authRepository, sessionManager)
            )
            LoginScreen(
                viewModel = vm,
                onLoginSuccess = {
                    rootNavController.navigate(Screen.Home.route) {
                        popUpTo(Screen.Login.route) { inclusive = true }
                    }
                }
            )
        }

        composable(Screen.Home.route) {
            val user = sessionManager.currentUser ?: return@composable
            val navItems = remember(user.role) { bottomNavItemsForRole(user.role) }
            val innerNavController = rememberNavController()

            MainScaffold(
                navItems = navItems,
                innerNavController = innerNavController
            ) {
                MainNavHost(
                    innerNavController = innerNavController,
                    container = container,
                    sessionManager = sessionManager,
                    user = user,
                    startDestination = navItems.first().screen.route,
                    onLogout = {
                        sessionManager.clear()
                        rootNavController.navigate(Screen.Login.route) {
                            popUpTo(0) { inclusive = true }
                        }
                    }
                )
            }
        }
    }
}

@Composable
fun MainNavHost(
    innerNavController: NavHostController,
    container: AppContainer,
    sessionManager: SessionManager,
    user: com.del.delivery.data.model.User,
    startDestination: String,
    onLogout: () -> Unit
) {
    NavHost(navController = innerNavController, startDestination = startDestination) {
        composable(Screen.Home.route) {
            val vm: HomeViewModel = viewModel(
                factory = HomeViewModel.Factory(container.parcelRepository, sessionManager)
            )
            HomeScreen(viewModel = vm, onLogout = onLogout, onParcelClick = { parcelId ->
                innerNavController.navigate(Screen.ParcelDetail.createRoute(parcelId))
            })
        }

        composable(Screen.Parcels.route) {
            val vm: ParcelListViewModel = viewModel(
                factory = ParcelListViewModel.Factory(container.parcelRepository, sessionManager)
            )
            ParcelListScreen(viewModel = vm, onParcelClick = { parcelId ->
                innerNavController.navigate(Screen.ParcelDetail.createRoute(parcelId))
            })
        }

        composable(
            route = Screen.ParcelDetail.route,
            arguments = listOf(navArgument("parcelId") { type = NavType.StringType })
        ) { backStack ->
            val parcelId = backStack.arguments?.getString("parcelId") ?: return@composable
            val vm: ParcelDetailViewModel = viewModel(
                key = parcelId,
                factory = ParcelDetailViewModel.Factory(container.parcelRepository, sessionManager, parcelId)
            )
            ParcelDetailScreen(viewModel = vm, onBack = { innerNavController.popBackStack() })
        }

        composable(Screen.Routes.route) {
            val vm: RouteListViewModel = viewModel(
                factory = RouteListViewModel.Factory(container.routeRepository, sessionManager)
            )
            RouteListScreen(viewModel = vm)
        }

        composable(Screen.Chat.route) {
            ChatScreen(currentUser = user)
        }

        composable(Screen.Track.route) {
            val vm: TrackViewModel = viewModel(
                factory = TrackViewModel.Factory(container.parcelRepository, sessionManager)
            )
            TrackScreen(viewModel = vm, onMessageCourier = {
                innerNavController.navigate(Screen.Chat.route)
            })
        }

        composable(Screen.Profile.route) {
            val vm: ProfileViewModel = viewModel(
                factory = ProfileViewModel.Factory(sessionManager)
            )
            ProfileScreen(viewModel = vm, onLogout = onLogout)
        }
    }
}
