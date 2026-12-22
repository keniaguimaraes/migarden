class AddPestControlProductToPlants < ActiveRecord::Migration[7.0]
  def change
    add_column :plants, :pest_control_product, :string
  end
end
