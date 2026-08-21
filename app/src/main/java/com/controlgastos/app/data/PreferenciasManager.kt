package com.controlgastos.app.data

import android.content.Context
import androidx.datastore.preferences.core.doublePreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.preferencesDataStore
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

private val Context.dataStore by preferencesDataStore(name = "preferencias_control_gastos")

/**
 * Guarda el presupuesto mensual definido por el usuario usando DataStore
 * (reemplazo moderno de SharedPreferences). Es un único valor que se aplica
 * a cada mes; los gastos, en cambio, sí quedan agrupados por fecha real.
 */
class PreferenciasManager(private val context: Context) {

    private val clavePresupuesto = doublePreferencesKey("presupuesto_mensual")

    val presupuestoMensual: Flow<Double> = context.dataStore.data.map { preferencias ->
        preferencias[clavePresupuesto] ?: 0.0
    }

    suspend fun guardarPresupuesto(monto: Double) {
        context.dataStore.edit { preferencias ->
            preferencias[clavePresupuesto] = monto
        }
    }
}
