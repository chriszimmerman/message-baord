class Admin::TopicsController < Admin::BaseController
  def index
    @topics = Topic.order(:title)
    @topic = Topic.new
  end

  def create
    @topic = Topic.new(topic_params)
    if @topic.save
      redirect_to admin_topics_path, notice: "Topic created."
    else
      @topics = Topic.order(:title)
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    topic = Topic.find(params[:id])
    if topic.destroy
      redirect_to admin_topics_path, notice: "Topic deleted."
    else
      redirect_to admin_topics_path, alert: "Topics with posts cannot be deleted."
    end
  end

  private

  def topic_params
    params.require(:topic).permit(:title, :description)
  end
end
