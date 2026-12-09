class System < ApplicationRecord
  has_many :game_systems, dependent: :destroy
  has_many :games, through: :game_systems

  validates :ra_id, presence: true, uniqueness: true

  def self.attributes_from_api(resource)
    a = resource["attributes"]
    {
      ra_id: resource["id"].to_i,
      name: a["name"],
      name_full: a["nameFull"],
      name_short: a["nameShort"],
      manufacturer: a["manufacturer"],
      icon_url: a["iconUrl"],
      active: a["active"]
    }
  end
end
