class DashboardController < ApplicationController
  NEEDS_CARE = {
    watering: :needs_watering?,
    fertilization: :needs_fertilization?,
    insecticide: :needs_pest_control?
  }.freeze

  def index
    @plants = current_user.plants
                          .includes(:care_parameters, :care_logs, { photo_attachment: :blob })
                          .order(:name)

    @total_plants = @plants.count
    @needs_watering = @plants.count(&:needs_watering?)
    @needs_fertilization = @plants.count(&:needs_fertilization?)
    @needs_pest_control = @plants.count(&:needs_pest_control?)
    @plants_needing_care = @plants.select(&:needs_any_care?)
  end

  def new_fertilize_all
    @plants = plants_needing(:fertilization)
  end

  def fertilize_all
    apply_care(plants_needing(:fertilization), :fertilization, params[:product])
    redirect_to root_path, notice: "Plantas que precisavam de fertilização foram marcadas como fertilizadas."
  end

  def new_pest_control_all
    @plants = plants_needing(:insecticide)
  end

  def pest_control_all
    apply_care(plants_needing(:insecticide), :insecticide, params[:product])
    redirect_to root_path, notice: "Plantas que precisavam de controle de pragas foram marcadas como realizadas."
  end

  def water_selected
    apply_selected(:watering, "Plantas marcadas foram regadas.")
  end

  def new_fertilize_selected
    @plants = targeted_plants(:fertilization)
  end

  def fertilize_selected
    apply_selected(:fertilization, "Plantas marcadas foram fertilizadas.", params[:product])
  end

  def new_pest_control_selected
    @plants = targeted_plants(:insecticide)
  end

  def pest_control_selected
    apply_selected(:insecticide, "Plantas marcadas tiveram o controle de pragas realizado.", params[:product])
  end

  private

  def plants_needing(action_type)
    current_user.plants.select(&NEEDS_CARE[action_type])
  end

  def selected_plants
    current_user.plants.where(id: Array(params[:plant_ids]))
  end

  def targeted_plants(action_type)
    selected = selected_plants.to_a
    selected.presence || plants_needing(action_type)
  end

  def apply_selected(action_type, notice, product = nil)
    plants = targeted_plants(action_type)

    if plants.empty?
      redirect_to root_path, alert: "Nenhuma planta precisa deste cuidado agora."
      return
    end

    apply_care(plants, action_type, product)
    redirect_to root_path, notice: notice
  end

  def apply_care(plants, action_type, product = nil)
    attribute = Plant::CARE_PRODUCT_ATTRIBUTES[action_type]
    product = product.to_s.strip

    plants.each do |plant|
      plant.update!(attribute => product) if attribute && product.present?
      observation = attribute ? plant.public_send(attribute).presence : nil
      plant.care_logs.create!(action_type: action_type, performed_at: Date.current, observation: observation)
    end
  end
end
