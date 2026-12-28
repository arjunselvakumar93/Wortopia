extends RefCounted

static func restore(saved: Variant, products: Array) -> Dictionary:
	var basket := {}
	if saved is Dictionary:
		for word in products:
			var amount = saved.get(word,0)
			if (amount is int or amount is float) and amount == floor(amount) and amount > 0 and amount <= 9:
				basket[word] = int(amount)
	return basket

static func adjust(basket: Dictionary, word: String, delta: int, products: Array) -> void:
	if word not in products:
		return
	var count := clampi(int(basket.get(word,0))+delta,0,9)
	if count == 0:
		basket.erase(word)
	else:
		basket[word] = count

static func matches(basket: Dictionary, order: Dictionary) -> bool:
	if basket.size() != order.size():
		return false
	for word in order:
		if basket.get(word,0) != order[word]:
			return false
	return true

static func total_cents(basket: Dictionary, prices: Dictionary) -> int:
	var total := 0
	for word in basket:
		total += int(prices[word])*int(basket[word])
	return total
