class_name AlbumView
extends Control
## The album: one slot per piece. Also builds a piece's card, used by the toast and the win.


## Fills a sheet with a piece's card: its drawing, name, motif and what it bought.
static func open_card(sheet: KitSheet, tier: int) -> void:
	var texture := Pieces.texture(tier, true)
	if texture:
		sheet.add_image(texture, 220)
	var title := sheet.add_title(TranslationServer.translate(Pieces.name_key(tier)))
	title.add_theme_color_override("font_color", Pieces.ink(tier))
	sheet.add_text(TranslationServer.translate(Pieces.motif_key(tier)))
	sheet.add_text(TranslationServer.translate(Pieces.card_key(tier)))
