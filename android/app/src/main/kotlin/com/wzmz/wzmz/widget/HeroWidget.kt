package com.wzmz.wzmz.widget

import android.content.Context
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.action.ActionParameters
import androidx.glance.action.actionParametersOf
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.action.ActionCallback
import androidx.glance.appwidget.action.actionRunCallback
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.padding
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.wzmz.wzmz.MainActivity
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver
import es.antonborri.home_widget.actionStartActivity

/**
 * 위젯용사 홈 화면 위젯.
 *
 * 배경을 그리지 않는다. 위젯 영역이 투명해서 사용자의 배경화면 위에 캐릭터와
 * 버튼만 떠 있게 된다. 어떤 배경화면에서도 읽히도록 글자와 버튼은 반투명한
 * 어두운 말풍선 위에 둔다.
 *
 * 계산은 하지 않는다. Dart 쪽(lib/widget/widget_bridge.dart)이 저장한 값을
 * 읽어서 그리기만 하고, 버튼은 Dart 백그라운드 콜백을 부른다.
 */
class HeroWidget : GlanceAppWidget() {

  override val stateDefinition = HomeWidgetGlanceStateDefinition()

  override suspend fun provideGlance(context: Context, id: GlanceId) {
    provideContent { Content(context, currentState()) }
  }

  @Composable
  private fun Content(context: Context, state: HomeWidgetGlanceState) {
    val data = state.preferences
    val level = data.getInt("hero_level", 1)
    val hp = data.getInt("hero_hp", 100)
    val maxHp = data.getInt("hero_max_hp", 100)
    val pending = data.getInt("hero_pending", 0)
    val coins = data.getInt("hero_coins", 0)
    val resting = data.getBoolean("hero_resting", false)
    val event = data.getString("hero_event", null) ?: "앱을 한 번 열어 주세요"

    // 배경 없음: fillMaxSize 영역 전체가 투명하다.
    Column(
        modifier = GlanceModifier.fillMaxSize().padding(8.dp),
        verticalAlignment = Alignment.Bottom,
        horizontalAlignment = Alignment.Start,
    ) {
      Bubble(event)
      Spacer(GlanceModifier.padding(top = 4.dp))
      // TODO: 도트 스프라이트로 교체. 지금은 자리만 잡아 둔 글자 캐릭터.
      Text(
          text = if (resting) "(-_-) zZ" else "(`_´)ノ",
          style = TextStyle(fontSize = 28.sp, color = ColorProvider(Color.White)),
          modifier = GlanceModifier.clickable(actionStartActivity<MainActivity>(context)),
      )
      Bubble("Lv.$level  체력 $hp/$maxHp  ${coins}원")
      Spacer(GlanceModifier.padding(top = 4.dp))
      Row {
        ActionChip("보상 +$pending", "collect")
        Spacer(GlanceModifier.width(6.dp))
        ActionChip("음료수", "drink")
      }
    }
  }

  @Composable
  private fun Bubble(text: String) {
    Box(
        modifier =
            GlanceModifier.background(Color(0x99000000))
                .cornerRadius(8.dp)
                .padding(horizontal = 8.dp, vertical = 4.dp)
    ) {
      Text(text, style = TextStyle(fontSize = 12.sp, color = ColorProvider(Color.White)))
    }
  }

  @Composable
  private fun ActionChip(label: String, action: String) {
    Box(
        modifier =
            GlanceModifier.background(Color(0xCCE04A2F))
                .cornerRadius(12.dp)
                .padding(horizontal = 12.dp, vertical = 6.dp)
                .clickable(
                    actionRunCallback<HeroAction>(actionParametersOf(HeroAction.key to action))
                )
    ) {
      Text(
          label,
          style =
              TextStyle(
                  fontSize = 13.sp,
                  fontWeight = FontWeight.Bold,
                  color = ColorProvider(Color.White),
              ),
      )
    }
  }
}

/** 위젯 버튼: Dart 백그라운드 콜백으로 wzmz://<action> 을 보낸다. */
class HeroAction : ActionCallback {
  companion object {
    val key = ActionParameters.Key<String>("action")
  }

  override suspend fun onAction(context: Context, glanceId: GlanceId, parameters: ActionParameters) {
    val action = parameters[key] ?: "refresh"
    HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("wzmz://$action")).send()
  }
}

class HeroWidgetReceiver : HomeWidgetGlanceWidgetReceiver<HeroWidget>() {
  override val glanceAppWidget = HeroWidget()
}
