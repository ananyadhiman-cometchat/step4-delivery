package com.del.delivery.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.del.delivery.data.model.PARCEL_STATUS_LABELS
import com.del.delivery.ui.theme.StatusAssigned
import com.del.delivery.ui.theme.StatusDelivered
import com.del.delivery.ui.theme.StatusFailed
import com.del.delivery.ui.theme.StatusInTransit
import com.del.delivery.ui.theme.StatusOutForDelivery
import com.del.delivery.ui.theme.StatusPending

@Composable
fun ParcelStatusBadge(status: String) {
    val (bg, fg) = statusColors(status)
    Text(
        text = PARCEL_STATUS_LABELS[status] ?: status.replace('_', ' '),
        color = fg,
        fontSize = 11.sp,
        fontWeight = FontWeight.SemiBold,
        modifier = Modifier
            .clip(RoundedCornerShape(12.dp))
            .background(bg)
            .padding(horizontal = 10.dp, vertical = 4.dp)
    )
}

private fun statusColors(status: String): Pair<Color, Color> = when (status) {
    "pending" -> StatusPending to Color.White
    "assigned" -> StatusAssigned to Color.White
    "in_transit" -> StatusInTransit to Color.White
    "out_for_delivery" -> StatusOutForDelivery to Color.White
    "delivered" -> StatusDelivered to Color.White
    "failed" -> StatusFailed to Color.White
    else -> Color.Gray to Color.White
}
