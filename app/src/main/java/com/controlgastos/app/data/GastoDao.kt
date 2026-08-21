package com.controlgastos.app.data

import androidx.room.Dao
import androidx.room.Delete
import androidx.room.Insert
import androidx.room.Query
import kotlinx.coroutines.flow.Flow

@Dao
interface GastoDao {

    @Insert
    suspend fun insertar(gasto: Gasto)

    @Delete
    suspend fun eliminar(gasto: Gasto)

    /**
     * Devuelve los gastos registrados entre dos fechas (en millis), ordenados
     * del más reciente al más antiguo. Se usa para traer solo los gastos del
     * mes actual.
     */
    @Query("SELECT * FROM gastos WHERE fecha BETWEEN :inicio AND :fin ORDER BY fecha DESC")
    fun obtenerGastosEntreFechas(inicio: Long, fin: Long): Flow<List<Gasto>>
}
