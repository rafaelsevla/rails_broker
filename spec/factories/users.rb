FactoryBot.define do
  factory :user do
    full_name { Faker::Name.name }
    email_address { Faker::Internet.unique.email }
    cpf { Faker::Number.number(digits: 11) }
    password { "password123" }
    password_confirmation { "password123" }
    balance { 10000.00 }

    trait :low_balance do
      balance { 10.00 }
    end

    trait :zero_balance do
      balance { 0.00 }
    end

    trait :no_balance do
      balance { 0.00 }
    end

    trait :high_balance do
      balance { 100000.00 }
    end
  end
end
