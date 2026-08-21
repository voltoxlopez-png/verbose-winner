package com.controlgastos.app.data

/**
 * Categorías predefinidas para clasificar cada gasto.
 * Cada categoría tiene una etiqueta legible y un emoji para identificarla
 * rápido en la lista sin necesidad de íconos gráficos adicionales.
 */
enum class CategoriaGasto(val etiqueta: String, val emoji: String) {
    ALIMENTACION("Alimentación", "🍽️"),
    TRANSPORTE("Transporte", "🚌"),
    VIVIENDA("Vivienda", "🏠"),
    SALUD("Salud", "💊"),
    ENTRETENIMIENTO("Entretenimiento", "🎬"),
    EDUCACION("Educación", "📚"),
    OTROS("Otros", "📦")
}
