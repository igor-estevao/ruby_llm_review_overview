# This file should ensure the existence of records required to run the application in every environment.

products = {
  "Everyday Travel Backpack" => [
    "The backpack feels sturdy and the laptop sleeve is well padded.",
    "Great for commuting, but the side pocket is too tight for larger bottles.",
    "The zippers are smooth and the material handled light rain well.",
    "Comfortable straps, though the bag gets bulky when fully packed.",
    "Good value overall, but I wish it had more internal organization."
  ],
  "Countertop Espresso Maker" => [
    "The espresso tastes rich once the machine is dialed in.",
    "It heats quickly, which makes weekday mornings easier.",
    "The steam wand is powerful but takes practice to control.",
    "Cleaning the drip tray is simple, but the water tank feels small.",
    "Looks great on the counter and feels more premium than the price suggests."
  ],
  "Noise Cancelling Headphones" => [
    "The noise cancelling is excellent on flights and busy trains.",
    "Battery life is strong enough for several workdays.",
    "The ear cups are soft, but they get warm after long sessions.",
    "Call quality is clear indoors, but wind noise is noticeable outside.",
    "The app settings are useful, though pairing with multiple devices can be finicky."
  ]
}

products.each do |name, reviews|
  product = Product.find_or_create_by!(name: name)

  reviews.each do |body|
    product.reviews.find_or_create_by!(body: body)
  end

  puts "Seeded product ##{product.id}: #{product.name}"
end
