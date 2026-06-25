FactoryBot.define do
  factory :order do
    user { nil }
    asset { "MyString" }
    side { "9.99" }
    quantity { "9.99" }
    status { "MyString" }
    external_id { "MyString" }
    client_order_id { "MyString" }
  end
end
