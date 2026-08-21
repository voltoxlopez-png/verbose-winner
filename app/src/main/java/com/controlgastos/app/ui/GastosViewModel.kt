package com.controlgastos.app.ui

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.controlgastos.app.data.AppDatabase
import com.controlgastos.app.data.CategoriaGasto
import com.controlgastos.app.data.Gasto
import com.controlgastos.app.data.GastosRepository
import com.controlgastos.app.data.PreferenciasManager
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import java.util.Calendar

/**
 * Estado completo que necesita la pantalla principal: los gastos del mes,
 * el presupuesto definido y los totales ya calculados.
 */
data class EstadoPantallaPrincipal(
    val gastos: List<Gasto> = emptyList(),
    val presupuesto: Double = 0.0,
    val totalGastado: Double = 0.0,
    val gastosPorCategoria: Map<CategoriaGasto, Double> = emptyMap()
) {
    val restante: Double get() = presupuesto - totalGastado

    /** Proporción gastada respecto del presupuesto (0.0 a 1.0+). */
    val porcentajeUsado: Float
        get() = if (presupuesto <= 0.0) 0f else (totalGastado / presupuesto).toFloat()
}

class GastosViewModel(application: Application) : AndroidViewModel(application) {

    private val dao = AppDatabase.obtenerInstancia(application).gastoDao()
    private val preferencias = PreferenciasManager(application)
    private val repositorio = GastosRepository(dao, preferencias)

    val estado: StateFlow<EstadoPantallaPrincipal> = run {
        val (inicioDeMes, finDeMes) = rangoDelMesActual()
        combine(
            repositorio.obtenerGastosEntreFechas(inicioDeMes, finDeMes),
            repositorio.presupuestoMensual
        ) { gastos, presupuesto ->
            EstadoPantallaPrincipal(
                gastos = gastos,
                presupuesto = presupuesto,
                totalGastado = gastos.sumOf { it.monto },
                gastosPorCategoria = agruparPorCategoria(gastos)
            )
        }
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5000),
        initialValue = EstadoPantallaPrincipal()
    )

    fun agregarGasto(monto: Double, categoria: CategoriaGasto, descripcion: String) {
        viewModelScope.launch {
            repositorio.agregarGasto(
                Gasto(
                    monto = monto,
                    categoria = categoria.name,
                    descripcion = descripcion,
                    fecha = System.currentTimeMillis()
                )
            )
        }
    }

    fun eliminarGasto(gasto: Gasto) {
        viewModelScope.launch { repositorio.eliminarGasto(gasto) }
    }

    fun actualizarPresupuesto(monto: Double) {
        viewModelScope.launch { repositorio.actualizarPresupuesto(monto) }
    }

    private fun agruparPorCategoria(gastos: List<Gasto>): Map<CategoriaGasto, Double> =
        gastos
            .groupBy { it.categoria }
            .mapNotNull { (nombreCategoria, lista) ->
                CategoriaGasto.entries
                    .find { it.name == nombreCategoria }
                    ?.let { categoria -> categoria to lista.sumOf { it.monto } }
            }
            .toMap()

    /** Devuelve el primer y último instante (en millis) del mes calendario actual. */
    private fun rangoDelMesActual(): Pair<Long, Long> {
        val calendario = Calendar.getInstance().apply {
            set(Calendar.DAY_OF_MONTH, 1)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val inicio = calendario.timeInMillis

        calendario.add(Calendar.MONTH, 1)
        calendario.add(Calendar.MILLISECOND, -1)
        val fin = calendario.timeInMillis

        return inicio to fin
    }
}
