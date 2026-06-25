require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'associations' do
    it { should have_many(:sessions).dependent(:destroy) }
    it { should have_many(:orders) }
    it { should have_many(:transactions) }
  end

  describe 'validations' do
    it { should validate_presence_of(:full_name) }
    it { should validate_presence_of(:email_address) }
    it { should validate_presence_of(:cpf) }

    describe 'uniqueness validations' do
      before do
        create(:user, email_address: 'test@example.com', cpf: '12345678901')
      end

      it { should validate_uniqueness_of(:email_address).case_insensitive }
      it { should validate_uniqueness_of(:cpf).case_insensitive }
    end

    # Email format validation
    it { should allow_value('user@example.com').for(:email_address) }
    it { should allow_value('user.name@example.com').for(:email_address) }
    it { should_not allow_value('invalid_email').for(:email_address) }
    it { should_not allow_value('user@').for(:email_address) }
    it { should_not allow_value('@example.com').for(:email_address) }

    # Balance validation
    it { should validate_numericality_of(:balance).is_greater_than_or_equal_to(0) }
  end

  describe 'password' do
    it 'encrypts the password' do
      user = build(:user)
      expect(user.password_digest).to be_present
      expect(user.password_digest).not_to eq('password123')
    end

    it 'validates password confirmation' do
      user = build(:user, password_confirmation: 'different')
      expect(user).not_to be_valid
      expect(user.errors[:password_confirmation]).to include("doesn't match Password")
    end

    it 'requires a password' do
      user = build(:user, password: nil, password_confirmation: nil)
      expect(user).not_to be_valid
    end

    it 'requires password with minimum 6 characters' do
      user = build(:user, password: '12345', password_confirmation: '12345')
      expect(user).not_to be_valid
      expect(user.errors[:password]).to include("is too short (minimum is 6 characters)")
    end
  end

  describe 'normalizations' do
    it 'normalizes email to lowercase' do
      user = create(:user, email_address: 'USER@EXAMPLE.COM')
      expect(user.email_address).to eq('user@example.com')
    end

    it 'normalizes email removing whitespace' do
      user = create(:user, email_address: '  user@example.com  ')
      expect(user.email_address).to eq('user@example.com')
    end
  end

  describe '#sufficient_balance?' do
    let(:user) { create(:user, balance: 1000.00) }

    it 'returns true when balance is sufficient' do
      expect(user.sufficient_balance?(500.00)).to be true
    end

    it 'returns true when balance is exactly the amount' do
      expect(user.sufficient_balance?(1000.00)).to be true
    end

    it 'returns false when balance is insufficient' do
      expect(user.sufficient_balance?(1500.00)).to be false
    end

    it 'returns false when balance is zero' do
      user_zero = create(:user, :zero_balance)
      expect(user_zero.sufficient_balance?(1.00)).to be false
    end
  end

  describe '#debit!' do
    let(:user) { create(:user, balance: 1000.00) }

    context 'when balance is sufficient' do
      it 'debits the amount from balance' do
        expect {
          user.debit!(300.00)
        }.to change { user.balance }.from(1000.00).to(700.00)
      end

      it 'returns true' do
        expect(user.debit!(300.00)).to be true
      end

      it 'updates balance correctly with decimal values' do
        user.debit!(150.50)
        expect(user.balance).to eq(849.50)
      end
    end

    context 'when balance is insufficient' do
      it 'does not change the balance' do
        expect {
          user.debit!(1500.00)
        }.not_to change { user.balance }
      end

      it 'returns false' do
        expect(user.debit!(1500.00)).to be false
      end
    end

    context 'when amount is zero' do
      it 'does not change the balance' do
        expect {
          user.debit!(0)
        }.not_to change { user.balance }
      end

      it 'returns true' do
        expect(user.debit!(0)).to be true
      end
    end

    context 'with user without balance' do
      let(:user_zero) { create(:user, :zero_balance) }

      it 'returns false' do
        expect(user_zero.debit!(1.00)).to be false
      end

      it 'does not change the balance' do
        expect {
          user_zero.debit!(1.00)
        }.not_to change { user_zero.balance }
      end
    end
  end

  describe '#credit!' do
    let(:user) { create(:user, balance: 1000.00) }

    it 'credits the amount to balance' do
      expect {
        user.credit!(300.00)
      }.to change { user.balance }.from(1000.00).to(1300.00)
    end

    it 'returns true' do
      expect(user.credit!(300.00)).to be true
    end

    it 'updates balance correctly with decimal values' do
      user.credit!(150.50)
      expect(user.balance).to eq(1150.50)
    end

    it 'works with zero amount' do
      expect {
        user.credit!(0)
      }.not_to change { user.balance }
    end

    it 'works with user without balance' do
      user_zero = create(:user, :zero_balance)
      expect {
        user_zero.credit!(500.00)
      }.to change { user_zero.balance }.from(0.00).to(500.00)
    end

    it 'allows multiple credits' do
      user.credit!(100.00)
      user.credit!(200.00)
      expect(user.balance).to eq(1300.00)
    end
  end

  describe 'alias methods' do
    let(:user) { create(:user, full_name: 'João Silva', email_address: 'joao@email.com') }

    describe '#name' do
      it 'returns the full_name' do
        expect(user.name).to eq('João Silva')
      end
    end

    describe '#email' do
      it 'returns the email_address' do
        expect(user.email).to eq('joao@email.com')
      end
    end
  end

  describe 'integration scenarios' do
    it 'allows debit and credit in sequence' do
      user = create(:user, balance: 1000.00)

      user.debit!(300.00)
      expect(user.balance).to eq(700.00)

      user.credit!(500.00)
      expect(user.balance).to eq(1200.00)

      user.debit!(200.00)
      expect(user.balance).to eq(1000.00)
    end

    it 'does not allow debit that would leave negative balance' do
      user = create(:user, balance: 100.00)

      expect(user.debit!(101.00)).to be false
      expect(user.balance).to eq(100.00)
    end

    it 'allows exact debit of the balance' do
      user = create(:user, balance: 100.00)

      expect(user.debit!(100.00)).to be true
      expect(user.balance).to eq(0.00)
    end
  end

  describe 'CPF validation' do
    it 'allows CPF with only numbers' do
      user = build(:user, cpf: '12345678901')
      expect(user).to be_valid
    end

    it 'does not allow CPF with special characters' do
      user = build(:user, cpf: '123.456.789-01')
      expect(user).not_to be_valid
      expect(user.errors[:cpf]).to include('must contain only numbers')
    end

    it 'validates unique CPF' do
      create(:user, cpf: '12345678901')
      user = build(:user, cpf: '12345678901')
      expect(user).not_to be_valid
      expect(user.errors[:cpf]).to include('has already been taken')
    end
  end
end
