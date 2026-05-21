class PizzaController < ApplicationController
  # GET /pizza
  def index
    @pizzas = Pizza.all
    render json: @pizzas
  end

  # GET /pizza/1
  def show
    @pizza = Pizza.find(params[:id])
    render json: @pizza
  end

  # POST /pizza
  def create
    @pizza = Pizza.new(pizza_params)
    if @pizza.save
      PendoTracker.track(
        event: "pizza_created",
        properties: {
          pizza_id: @pizza.id.to_s,
          pizza_name: @pizza.name,
          ingredients: @pizza.ingredients.to_a.join(", "),
          ingredients_count: @pizza.ingredients.to_a.length
        }
      )
      render json: @pizza, status: :created
    else
      PendoTracker.track(
        event: "pizza_creation_failed",
        properties: {
          validation_errors: @pizza.errors.full_messages.join(", "),
          submitted_name: pizza_params[:name].to_s,
          submitted_ingredients_count: pizza_params.fetch(:ingredients, []).length
        }
      )
      render json: @pizza.errors, status: :unprocessable_entity
    end
  end

  # Only allow the white list through.
  def pizza_params
    params.require(:pizza).permit(:name, ingredients: [])
  end
end
