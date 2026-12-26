class User < ApplicationRecord
  has_secure_password

  has_many :messages, dependent: :destroy
  has_many :received_private_messages, class_name: 'PrivateMessage', foreign_key: :user_id, dependent: :destroy
  has_many :sent_private_messages, class_name: 'PrivateMessage', foreign_key: :sender_id, dependent: :destroy

  before_save { self.email = email.downcase }

  validates :firstname, presence: true, length: { maximum: 70 }
  validates :lastname,  presence: true, length: { maximum: 70 }
  validates :email, presence: true, length: { maximum: 255 },
                    uniqueness: { case_sensitive: false },
                    format: { with: /\A[^@\s]+@(?:[-a-z0-9]+\.)+[a-z]{2,}\z/i }
  # allow_nil lets people update their profile without retyping the password;
  # has_secure_password still requires one on sign-up.
  validates :password, length: { minimum: 5 }, allow_nil: true

  def fullname
    "#{firstname} #{lastname}"
  end

  def initials
    "#{firstname[0]}#{lastname[0]}".upcase
  end

  # Everyone this user has exchanged a direct message with, most recent first.
  def conversation_partners
    ids = PrivateMessage.where(sender_id: id).or(PrivateMessage.where(user_id: id))
                        .order(created_at: :desc)
                        .pluck(:sender_id, :user_id).flatten.uniq - [id]
    User.where(id: ids).index_by(&:id).values_at(*ids).compact
  end
end
