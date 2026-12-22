class AddFertilizerToPlants < ActiveRecord::Migration[7.0]
  def change
    add_column :plants, :fertilizer, :string
  end
end
