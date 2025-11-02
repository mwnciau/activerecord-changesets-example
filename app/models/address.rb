class Address < ApplicationRecord
  KINDS = %w[Home Work]

  belongs_to :person, inverse_of: :addresses

  validates :kind, presence: true, inclusion: { in: KINDS }, except_on: [:update_street]
  validates :street, presence: true

  def self.kind_options = KINDS.map { |kind| [kind, kind] }.to_h
end
