package com.controlgastos.app.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Card
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FloatingActionButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.controlgastos.app.data.CategoriaGasto
import com.controlgastos.app.data.Gasto
import com.controlgastos.app.ui.GastosViewModel
import java.text.NumberFormat
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HomeScreen(viewModel: GastosViewModel, alPresionarAgregar: () -> Unit) {
    val estado by viewModel.estado.collectAsState()
    var mostrarDialogoPresupuesto by remember { mutableStateOf(false) }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Control de Gastos") },
                actions = {
                    IconButton(onClick = { mostrarDialogoPresupuesto = true }) {
                        Icon(Icons.Default.Edit, contentDescription = "Editar presupuesto")
                    }
                }
            )
        },
        floatingActionButton = {
            FloatingActionButton(onClick = alPresionarAgregar) {
                Icon(Icons.Default.Add, contentDescription = "Agregar gasto")
            }
        }
    ) { padding ->
        LazyColumn(
            modifier = Modifier
                .padding(padding)
                .fillMaxSize()
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            item {
                TarjetaPresupuesto(
                    presupuesto = estado.presupuesto,
                    gastado = estado.totalGastado,
                    restante = estado.restante,
                    porcentaje = estado.porcentajeUsado
                )
            }

            if (estado.gastosPorCategoria.isNotEmpty()) {
                item { Text("Gastos por categoría", style = MaterialTheme.typography.titleMedium) }
                items(
                    items = estado.gastosPorCategoria.entries.sortedByDescending { it.value }.toList(),
                    key = { it.key.name }
                ) { entrada ->
                    FilaCategoria(entrada.key, entrada.value, estado.totalGastado)
                }
            }

            item { Text("Movimientos recientes", style = MaterialTheme.typography.titleMedium) }

            if (estado.gastos.isEmpty()) {
                item {
                    Text(
                        "Todavía no registraste gastos este mes. Tocá el botón + para agregar el primero.",
                        style = MaterialTheme.typography.bodyLarge
                    )
                }
            } else {
                items(estado.gastos, key = { it.id }) { gasto ->
                    FilaGasto(gasto = gasto, alEliminar = { viewModel.eliminarGasto(gasto) })
                }
            }
        }
    }

    if (mostrarDialogoPresupuesto) {
        DialogoPresupuesto(
            presupuestoActual = estado.presupuesto,
            alConfirmar = {
                viewModel.actualizarPresupuesto(it)
                mostrarDialogoPresupuesto = false
            },
            alCancelar = { mostrarDialogoPresupuesto = false }
        )
    }
}

@Composable
private fun TarjetaPresupuesto(presupuesto: Double, gastado: Double, restante: Double, porcentaje: Float) {
    val formato = formatoMoneda()
    val colorBarra = when {
        presupuesto <= 0.0 -> MaterialTheme.colorScheme.secondary
        porcentaje >= 1f -> MaterialTheme.colorScheme.error
        porcentaje >= 0.8f -> Color(0xFFF9A825)
        else -> MaterialTheme.colorScheme.primary
    }

    Card(shape = RoundedCornerShape(16.dp)) {
        Column(modifier = Modifier.padding(20.dp)) {
            if (presupuesto <= 0.0) {
                Text("Todavía no definiste un presupuesto mensual.", style = MaterialTheme.typography.bodyLarge)
                Text("Tocá el ícono ✏️ de arriba para definirlo.", style = MaterialTheme.typography.bodyLarge)
            } else {
                Text("Presupuesto del mes", style = MaterialTheme.typography.titleMedium)
                Spacer(Modifier.height(8.dp))
                LinearProgressIndicator(
                    progress = { porcentaje.coerceIn(0f, 1f) },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(10.dp)
                        .clip(RoundedCornerShape(6.dp)),
                    color = colorBarra
                )
                Spacer(Modifier.height(12.dp))
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Column {
                        Text("Gastado", style = MaterialTheme.typography.bodyMedium)
                        Text(formato.format(gastado), fontWeight = FontWeight.Bold)
                    }
                    Column(horizontalAlignment = Alignment.End) {
                        Text(
                            if (restante >= 0) "Disponible" else "Excedido",
                            style = MaterialTheme.typography.bodyMedium
                        )
                        Text(
                            formato.format(kotlin.math.abs(restante)),
                            fontWeight = FontWeight.Bold,
                            color = if (restante >= 0) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.error
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun FilaCategoria(categoria: CategoriaGasto, monto: Double, total: Double) {
    val formato = formatoMoneda()
    val proporcion = if (total > 0) (monto / total).toFloat() else 0f

    Column(modifier = Modifier.fillMaxWidth().padding(vertical = 4.dp)) {
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            Text("${categoria.emoji} ${categoria.etiqueta}")
            Text(formato.format(monto), fontWeight = FontWeight.SemiBold)
        }
        Spacer(Modifier.height(4.dp))
        LinearProgressIndicator(
            progress = { proporcion.coerceIn(0f, 1f) },
            modifier = Modifier
                .fillMaxWidth()
                .height(6.dp)
                .clip(RoundedCornerShape(4.dp))
        )
    }
}

@Composable
private fun FilaGasto(gasto: Gasto, alEliminar: () -> Unit) {
    val formato = formatoMoneda()
    val categoria = CategoriaGasto.entries.find { it.name == gasto.categoria } ?: CategoriaGasto.OTROS
    val fechaTexto = remember(gasto.fecha) {
        SimpleDateFormat("dd MMM, HH:mm", Locale("es", "ES")).format(Date(gasto.fecha))
    }

    Card {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(12.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(categoria.emoji, style = MaterialTheme.typography.titleLarge)
                Spacer(Modifier.width(12.dp))
                Column {
                    Text(gasto.descripcion.ifBlank { categoria.etiqueta }, fontWeight = FontWeight.SemiBold)
                    Text(fechaTexto, style = MaterialTheme.typography.bodyMedium)
                }
            }
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(formato.format(gasto.monto), fontWeight = FontWeight.Bold)
                IconButton(onClick = alEliminar) {
                    Icon(Icons.Default.Delete, contentDescription = "Eliminar gasto")
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun DialogoPresupuesto(
    presupuestoActual: Double,
    alConfirmar: (Double) -> Unit,
    alCancelar: () -> Unit
) {
    var texto by remember {
        mutableStateOf(if (presupuestoActual > 0) presupuestoActual.toString() else "")
    }

    AlertDialog(
        onDismissRequest = alCancelar,
        title = { Text("Presupuesto mensual") },
        text = {
            OutlinedTextField(
                value = texto,
                onValueChange = { texto = it },
                label = { Text("Monto") },
                singleLine = true
            )
        },
        confirmButton = {
            TextButton(onClick = {
                val monto = texto.replace(",", ".").toDoubleOrNull()
                if (monto != null && monto >= 0) alConfirmar(monto)
            }) { Text("Guardar") }
        },
        dismissButton = {
            TextButton(onClick = alCancelar) { Text("Cancelar") }
        }
    )
}

private fun formatoMoneda(): NumberFormat = NumberFormat.getCurrencyInstance(Locale("es", "MX"))
