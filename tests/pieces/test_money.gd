extends GutTest
## Scores are shown as money in the current language's format.


func test_spanish() -> void:
	assert_eq(Money.format(123450, "es"), "$ 1.234,50")
	assert_eq(Money.format(10, "es"), "$ 0,10")
	assert_eq(Money.format(2000000, "es"), "$ 20.000,00")
	assert_eq(Money.format(0, "es"), "$ 0,00")


func test_english() -> void:
	assert_eq(Money.format(123450, "en"), "$1,234.50")
	assert_eq(Money.format(10, "en"), "$0.10")
	assert_eq(Money.format(123456789, "en"), "$1,234,567.89")
