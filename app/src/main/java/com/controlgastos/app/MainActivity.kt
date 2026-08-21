package com.controlgastos.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.viewModels
import androidx.compose.runtime.Composable
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import com.controlgastos.app.ui.GastosViewModel
import com.controlgastos.app.ui.screens.AddExpenseScreen
import com.controlgastos.app.ui.screens.HomeScreen
import com.controlgastos.app.ui.theme.ControlGastosTheme

class MainActivity : ComponentActivity() {

    private val viewModel: GastosViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            ControlGastosTheme {
                AppNavegacion(viewModel)
            }
        }
    }
}

@Composable
fun AppNavegacion(viewModel: GastosViewModel) {
    val navController = rememberNavController()
    NavHost(navController = navController, startDestination = "inicio") {
        composable("inicio") {
            HomeScreen(
                viewModel = viewModel,
                alPresionarAgregar = { navController.navigate("agregar") }
            )
        }
        composable("agregar") {
            AddExpenseScreen(
                viewModel = viewModel,
                alGuardar = { navController.popBackStack() },
                alCancelar = { navController.popBackStack() }
            )
        }
    }
}
