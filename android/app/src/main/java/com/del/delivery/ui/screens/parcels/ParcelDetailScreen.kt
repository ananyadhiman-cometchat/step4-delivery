package com.del.delivery.ui.screens.parcels

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Circle
import androidx.compose.material.icons.filled.RadioButtonUnchecked
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.del.delivery.data.model.DemoAccounts
import com.del.delivery.data.model.Parcel
import com.del.delivery.data.model.ParcelEvent
import com.del.delivery.data.model.PARCEL_STATUS_LABELS
import com.del.delivery.data.model.PARCEL_STATUS_ORDER
import com.del.delivery.ui.components.ParcelStatusBadge
import com.del.delivery.ui.theme.StatusDelivered
import com.del.delivery.ui.theme.StatusPending

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ParcelDetailScreen(
    viewModel: ParcelDetailViewModel,
    onBack: () -> Unit
) {
    val state = viewModel.state
    val snackbarHostState = remember { SnackbarHostState() }

    LaunchedEffect(state.error, state.successMessage) {
        state.error?.let { snackbarHostState.showSnackbar(it); viewModel.clearMessages() }
        state.successMessage?.let { snackbarHostState.showSnackbar(it); viewModel.clearMessages() }
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(state.parcel?.trackingNumber ?: "Parcel Detail") },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
                    }
                },
                actions = {
                    IconButton(onClick = viewModel::load) {
                        Icon(Icons.Default.Refresh, contentDescription = "Refresh")
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = MaterialTheme.colorScheme.primary,
                    titleContentColor = MaterialTheme.colorScheme.onPrimary,
                    navigationIconContentColor = MaterialTheme.colorScheme.onPrimary,
                    actionIconContentColor = MaterialTheme.colorScheme.onPrimary
                )
            )
        },
        snackbarHost = { SnackbarHost(snackbarHostState) }
    ) { padding ->
        if (state.isLoading) {
            Box(Modifier.fillMaxSize().padding(padding), contentAlignment = Alignment.Center) {
                CircularProgressIndicator()
            }
        } else {
            val parcel = state.parcel
            if (parcel == null) {
                Box(Modifier.fillMaxSize().padding(padding), contentAlignment = Alignment.Center) {
                    Text("Parcel not found", color = MaterialTheme.colorScheme.error)
                }
            } else {
                LazyColumn(
                    modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp),
                    verticalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    item { StatusStepperCard(parcel = parcel) }
                    item { ParcelInfoCard(parcel = parcel) }
                    item {
                        ActionsCard(
                            parcel = parcel,
                            userRole = viewModel.userRole,
                            userUid = viewModel.userUid,
                            isPatching = state.isPatching,
                            onUpdateStatus = viewModel::updateStatus,
                            onAssignCourier = viewModel::assignCourier
                        )
                    }
                    if (state.events.isNotEmpty()) {
                        item {
                            Text(
                                "Event Timeline",
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.Bold
                            )
                        }
                        items(state.events.sortedByDescending { it.occurredAt }, key = { it.id }) { event ->
                            EventCard(event = event)
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun StatusStepperCard(parcel: Parcel) {
    Card(Modifier.fillMaxWidth()) {
        Column(Modifier.padding(16.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text("Status", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                ParcelStatusBadge(parcel.status)
            }
            Spacer(Modifier.height(16.dp))

            if (parcel.status != "failed") {
                PARCEL_STATUS_ORDER.forEachIndexed { index, step ->
                    val currentIndex = PARCEL_STATUS_ORDER.indexOf(parcel.status)
                    val isPast = index < currentIndex
                    val isCurrent = index == currentIndex
                    val stepColor = when {
                        isCurrent -> StatusDelivered
                        isPast -> StatusDelivered.copy(alpha = 0.6f)
                        else -> Color.Gray.copy(alpha = 0.4f)
                    }
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(
                            imageVector = when {
                                isPast || isCurrent -> Icons.Default.CheckCircle
                                else -> Icons.Default.RadioButtonUnchecked
                            },
                            contentDescription = null,
                            tint = stepColor,
                            modifier = Modifier.size(20.dp)
                        )
                        Spacer(Modifier.width(8.dp))
                        Text(
                            PARCEL_STATUS_LABELS[step] ?: step,
                            style = MaterialTheme.typography.bodyMedium,
                            fontWeight = if (isCurrent) FontWeight.Bold else FontWeight.Normal,
                            color = if (isCurrent) MaterialTheme.colorScheme.onSurface else Color.Gray
                        )
                    }
                    if (index < PARCEL_STATUS_ORDER.lastIndex) {
                        Icon(
                            imageVector = Icons.Default.Circle,
                            contentDescription = null,
                            tint = Color.Gray.copy(alpha = 0.3f),
                            modifier = Modifier.size(8.dp).padding(start = 6.dp)
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun ParcelInfoCard(parcel: Parcel) {
    Card(Modifier.fillMaxWidth()) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("Parcel Info", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            HorizontalDivider()
            InfoRow("Description", parcel.description)
            InfoRow("Value", "\$${parcel.declaredValue}")
            InfoRow("Pickup", parcel.pickupAddress)
            InfoRow("Delivery", parcel.deliveryAddress)
            InfoRow("Customer", parcel.customerName ?: parcel.customerUid)
            InfoRow("ETA", parcel.estimatedDelivery.take(10))
            parcel.deliveredAt?.let { InfoRow("Delivered At", it.take(10)) }
            parcel.courierUid?.let { InfoRow("Courier", parcel.courierName ?: it) }
        }
    }
}

@Composable
private fun InfoRow(label: String, value: String) {
    Row(Modifier.fillMaxWidth()) {
        Text(
            "$label: ",
            style = MaterialTheme.typography.bodyMedium,
            fontWeight = FontWeight.SemiBold,
            modifier = Modifier.width(100.dp)
        )
        Text(
            value,
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.weight(1f)
        )
    }
}

@Composable
private fun ActionsCard(
    parcel: Parcel,
    userRole: String,
    userUid: String,
    isPatching: Boolean,
    onUpdateStatus: (String, String?) -> Unit,
    onAssignCourier: (String) -> Unit
) {
    var showStatusMenu by remember { mutableStateOf(false) }
    var showAssignDialog by remember { mutableStateOf(false) }
    var noteText by remember { mutableStateOf("") }

    val canUpdateStatus = when (userRole) {
        "admin", "dispatcher" -> true
        "courier" -> parcel.courierUid == userUid
        else -> false
    }
    val canAssign = userRole == "admin" || userRole == "dispatcher"

    if (!canUpdateStatus && !canAssign) return

    Card(
        Modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant)
    ) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text("Actions", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)

            OutlinedTextField(
                value = noteText,
                onValueChange = { noteText = it },
                label = { Text("Add note (optional)") },
                modifier = Modifier.fillMaxWidth(),
                singleLine = true
            )

            if (canUpdateStatus) {
                Box {
                    Button(
                        onClick = { showStatusMenu = true },
                        enabled = !isPatching,
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        if (isPatching) CircularProgressIndicator(Modifier.size(16.dp), strokeWidth = 2.dp)
                        else Text("Update Status")
                    }
                    DropdownMenu(
                        expanded = showStatusMenu,
                        onDismissRequest = { showStatusMenu = false }
                    ) {
                        val nextStatuses = if (userRole == "courier") {
                            listOf("in_transit", "out_for_delivery", "delivered", "failed")
                        } else {
                            listOf("pending", "assigned", "in_transit", "out_for_delivery", "delivered", "failed")
                        }
                        nextStatuses.forEach { status ->
                            DropdownMenuItem(
                                text = { Text(PARCEL_STATUS_LABELS[status] ?: status) },
                                onClick = {
                                    showStatusMenu = false
                                    onUpdateStatus(status, noteText.ifBlank { null })
                                    noteText = ""
                                }
                            )
                        }
                    }
                }
            }

            if (canAssign && parcel.status == "pending") {
                var showCourierMenu by remember { mutableStateOf(false) }
                Box {
                    OutlinedButton(
                        onClick = { showCourierMenu = true },
                        enabled = !isPatching,
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Text("Assign Courier")
                    }
                    DropdownMenu(
                        expanded = showCourierMenu,
                        onDismissRequest = { showCourierMenu = false }
                    ) {
                        listOf(
                            "del-cur-001" to "Lena Courier",
                        ).forEach { (uid, name) ->
                            DropdownMenuItem(
                                text = { Text("$name ($uid)") },
                                onClick = {
                                    showCourierMenu = false
                                    onAssignCourier(uid)
                                }
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun EventCard(event: ParcelEvent) {
    Card(Modifier.fillMaxWidth()) {
        Column(Modifier.padding(12.dp)) {
            Row(horizontalArrangement = Arrangement.SpaceBetween, modifier = Modifier.fillMaxWidth()) {
                Text(
                    event.eventType.replace('_', ' ').replaceFirstChar { it.uppercase() },
                    style = MaterialTheme.typography.bodyMedium,
                    fontWeight = FontWeight.SemiBold
                )
                Text(
                    event.occurredAt.take(10),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
            event.note?.let {
                Spacer(Modifier.height(4.dp))
                Text(it, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            Spacer(Modifier.height(2.dp))
            Text(
                "by ${event.actorUid}",
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}
