package com.controlgastos.app.data

import kotlinx.coroutines.flow.Flow

/**
 * Punto único de acceso a los datos de la app: intermedia entre el
 * ViewModel y las dos fuentes reales (Room para los gastos, DataStore
 * para el presupuesto).
 */
class GastosRepository(
    private val dao: GastoDao,
    private val preferencias: PreferenciasManager
) {
    val presupuestoMensual: Flow<Double> = preferencias.presupuestoMensual

    fun obtenerGastosEntreFechas(inicio: Long, fin: Long): Flow<List<Gasto>> =
        dao.obtenerGastosEntreFechas(inicio, fin)

    suspend fun agregarGasto(gasto: Gasto) = dao.insertar(gasto)

    suspend fun eliminarGasto(gasto: Gasto) = dao.eliminar(gasto)

    suspend fun actualizarPresupuesto(monto: Double) = preferencias.guardarPresupuesto(monto)
}
