defmodule ArcoLiveStorybookWeb.IconCatalogData do
  @moduledoc false

  @groups [
    %{title: "方向指示类图标 · 线性（34）", icons: ~w(
      arrow_down arrow_fall arrow_left arrow_right arrow_rise arrow_up caret_down caret_left 
      caret_right caret_up double_down double_left double_right double_up down_circle down 
      drag_arrow expand left_circle left menu_fold menu_unfold right_circle right 
      rotate_left rotate_right shrink swap to_bottom to_left to_right to_top 
      up_circle up
    )},
    %{title: "提示建议类图标 · 线性（17）", icons: ~w(
      check_circle check_square check clock_circle close_circle close exclamation_circle exclamation 
      info_circle info minus_circle minus plus_circle plus question_circle question 
      stop
    )},
    %{title: "提示建议类图标 · 面性（8）", icons: ~w(
      check_circle_fill close_circle_fill exclamation_circle_fill exclamation_polygon_fill info_circle_fill minus_circle_fill plus_circle_fill question_circle_fill
    )},
    %{title: "交互按钮类图标 · 线性（39）", icons: ~w(
      at cloud_download code_block code_square code customer_service download export 
      eye_invisible eye heart history home import launch list 
      message_banned message more_vertical more poweroff refresh reply save 
      scan search select_all send settings share_alt share_external share_internal 
      star sync thumb_down thumb_up translate upload voice
    )},
    %{title: "交互按钮类图标 · 面性（4）", icons: ~w(
      heart_fill star_fill thumb_down_fill thumb_up_fill
    )},
    %{title: "编辑类图标 · 线性（42）", icons: ~w(
      align_center align_left align_right attachment bg_colors bold brush copy 
      delete edit eraser filter find_replace font_colors formula h1 
      h2 h3 h4 h5 h6 h7 highlight italic 
      line_height link oblique_line ordered_list original_size paste quote redo 
      scissor sort_ascending sort_descending sort strikethrough underline undo unordered_list 
      zoom_in zoom_out
    )},
    %{title: "影音类图标 · 线性（16）", icons: ~w(
      backward forward fullscreen_exit fullscreen live_broadcast music mute pause_circle 
      pause play_arrow play_circle record_stop record skip_next skip_previous sound
    )},
    %{title: "影音类图标 · 面性（7）", icons: ~w(
      mute_fill pause_circle_fill play_arrow_fill play_circle_fill skip_next_fill skip_previous_fill sound_fill
    )},
    %{title: "商标类图标 · 线性（13）", icons: ~w(
      alipay_circle code_sandbox codepen facebook github gitlab google qq_zone 
      qq twitter wechat wechatpay weibo
    )},
    %{title: "商标类图标 · 面性（6）", icons: ~w(
      faceBook_circle_fill facebook_square_fill google_circle_fill qq_circle_fill twitter_circle_fill weibo_circle_fill
    )},
    %{title: "商标类图标 · 多色（4）", icons: ~w(
      bytedance_color lark_color tiktok_color xigua_color
    )},
    %{title: "通用类图标 · 线性（84）", icons: ~w(
      apps archive book branch bug bulb calendar_clock calendar 
      camera cloud command common compass copyright dashboard desktop 
      dice drag_dot_vertical drag_dot drive_file ear email empty experiment 
      file_audio file_image file_pdf file_video file fire folder_add folder_delete 
      folder gift idcard image_close image interaction language layout 
      loading location lock loop man menu mind_mapping mobile 
      moon mosaic nav notification_close notification palette pen phone 
      printer public pushpin qrcode robot_add robot safe schedule 
      shake skin stamp storage subscribe_add subscribe subscribed sun 
      tag tags thunderbolt tool trophy unlock user_add user_group 
      user video_camera wifi woman
    )},
    %{title: "通用类图标 · 面性（8）", icons: ~w(
      chinese_fill english_fill face_frown_fill face_meh_fill face_smile_fill moon_fill pen_fill sun_fill
    )}
  ]

  def groups, do: @groups
end
