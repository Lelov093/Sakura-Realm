extends CanvasLayer

const VISTAS=["千年巨樱","树下仰望","漫天花吹雪","黄昏樱境","星河夜樱","巨樱湖畔"]

var state=Label.new()
var help=Label.new()
var tip=Label.new()
var font=SystemFont.new()

func tag(label:Label,pt:Vector2,size:int):
	add_child(label)
	label.position=pt
	label.add_theme_font_override("font",font)
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",Color("fffaf1"))
	label.add_theme_color_override("font_shadow_color",Color(0,0,0,.72))
	label.add_theme_constant_override("shadow_offset_y",2)
	label.add_theme_constant_override("shadow_outline_size",3)
	label.add_theme_constant_override("line_spacing",9)
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE

func _ready():
	font.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC","SimHei"])
	tag(state,Vector2(30,24),18)
	tag(tip,Vector2(30,836),17)
	tag(help,Vector2(32,175),19)
	var bg=StyleBoxFlat.new()
	bg.bg_color=Color(.026,.054,.082,.82)
	bg.set_corner_radius_all(12)
	bg.set_content_margin_all(28)
	help.add_theme_stylebox_override("normal",bg)
	help.hide()
	help.text="""星落千樱     /     千年樱境
F2 巨樱    F3 花海    F4 铃社    F5 树荫
F6 倒影    F7 一瓣入镜 / 重播    F8 花待渡
F9 星照千樱    F10 星河入湖    Shift + F9 沿当前朝向
W A S D    移动     ·     Shift    奔跑    ·    空格    跳跃
鼠标环顾    ·    Esc 释放    左键恢复     ·     滚轮    变焦
F    步行与飞行     ·     飞行时 空格 / Ctrl 升降
V    更换机位    ·    J    特写    ·    Home    花丘
G   花吹雪   ·   Y   浮游   ·   B   疏密   ·   M   下一幅
Ctrl + K    星河渐生     ·     K    星落千樱     ·     Shift + K    原地重播
1 2 3 4    朝雾、晴昼、夕照、星夜
[   ]    调整时间     ·     T    固定时刻
Z    暂停风与时钟
P    切换画质     ·     F11    全屏
H    隐藏界面     ·     F1    收起说明"""

func show_status(game):
	if not visible:return
	var m=int(game.hour*60.)
	var mode="飞行" if game.flying else "漫步"
	state.text="千年樱境    /    %s     ·     %02d:%02d"%[mode,m/60,m%60]
	if game.frozen:state.text+="    已暂停"
	elif not game.moving_time:state.text+="    时刻固定"
	if game.petals.floating:state.text+="    浮游"
	if game.low:state.text+="    流畅"
	tip.text="F9 星照千樱   F10 星河入湖   Shift + F9 当前朝向    F6–F8 湖畔    Z 暂停    F1 指南"
	if game.elapsed<14.:tip.text="WASD   移动    鼠标环顾   空格跳跃   Esc 释放    F   飞行    F6 倒影   F7 落樱   F8 花待渡    P   画质    H   隐藏    F1   指南"
	if game.message_time>0.:tip.text=game.message
	if not game.walker.captured:tip.text="单击画面恢复鼠标环顾　　·　　F1 操作指南"
	if help.visible:tip.text=""
