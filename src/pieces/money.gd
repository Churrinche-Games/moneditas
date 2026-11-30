class_name Money
extends RefCounted
## Amounts in cents shown as pesos: "$ 1.234,50" in Spanish, "$1,234.50" in English.


static func format(cents: int, lang: String) -> String:
	var spanish := lang.begins_with("es")
	var group := "." if spanish else ","
	var whole := str(cents / 100)
	var grouped := ""
	while whole.length() > 3:
		grouped = group + whole.right(3) + grouped
		whole = whole.left(-3)
	grouped = whole + grouped
	var decimals := "%02d" % (cents % 100)
	if spanish:
		return "$ %s,%s" % [grouped, decimals]
	return "$%s.%s" % [grouped, decimals]
