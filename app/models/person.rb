class Person < ApplicationRecord
  TITLES = %w[Mr Mrs Ms Dr]

  has_many :addresses, inverse_of: :person, dependent: :destroy
  accepts_nested_attributes_for :addresses, reject_if: -> { it[:id].blank? && it[:street].blank? }, allow_destroy: true

  validates :name, presence: true
  validates :title, presence: true, inclusion: { in: TITLES }

  def self.title_options = TITLES.map { |title| [title, title] }.to_h
end
