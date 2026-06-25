# frozen_string_literal: true

class User < ApplicationRecord
  has_secure_password

  has_many :sessions, dependent: :destroy
  has_many :orders
  has_many :transactions

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :full_name, presence: true
  validates :cpf, presence: true, uniqueness: true
  validates :email_address, presence: true, uniqueness: true,
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :balance, numericality: { greater_than_or_equal_to: 0 }
  validates :password, length: { minimum: 6 }, if: -> { password.present? }

   validates :cpf, format: {
    with: /\A\d{11}\z/,
    message: "must contain only numbers"
  }

  def sufficient_balance?(amount)
    balance >= amount
  end

  def debit!(amount)
    return false unless sufficient_balance?(amount)
    update!(balance: balance - amount)
  end

  def credit!(amount)
    update!(balance: balance + amount)
  end

  def name
    full_name
  end

  def email
    email_address
  end
end
