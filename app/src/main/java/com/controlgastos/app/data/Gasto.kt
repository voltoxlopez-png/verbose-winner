package com.controlgastos.app.data

import androidx.room.Entity
import androidx.room.PrimaryKey

/**
 * Representa un gasto individual guardado en la base de datos local (Room).
 *
 * @property monto valor gastado, siempre positivo.
 * @property categoria nombre del enum [CategoriaGasto] (se guarda como texto).
 * @property descripcion detalle opcional escrito por el usuario.
 * @property fecha momento en que se registró el gasto (epoch millis).
 */
@Entity(tableName = "gastos")
data class Gasto(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val monto: Double,
    val categoria: String,
    val descripcion: String,
    val fecha: Long
)
