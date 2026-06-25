FactoryBot.define do
  factory :transaction do
    user { nil }
    order { nil }
    amount { "9.99" }
    transaction_type { "MyString" }
    description { "MyText" }
  end
end
