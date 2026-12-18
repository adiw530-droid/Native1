package com.pblabs.android.ui.components

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.pblabs.android.R

@Composable
fun PblabsBrandLogo(
  modifier: Modifier = Modifier,
  size: Dp = 156.dp,
) {
  Image(
    painter = painterResource(id = R.drawable.img_pblabs_logo_1797635416312),
    contentDescription = stringResource(R.string.logo_content_description),
    contentScale = ContentScale.Fit,
    modifier =
      modifier
        .size(size)
        .clip(RoundedCornerShape(16.dp))
        .testTag("pblabs_brand_logo"),
  )
}
