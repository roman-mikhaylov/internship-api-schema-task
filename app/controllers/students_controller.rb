class StudentsController < ApplicationController
  #protect_from_forgery with: :null_session

  def create
    student = Student.new(student_params)

    if student.save
      auth_token = generate_token(student.id)
      student.update!(auth_token: auth_token)
      response.headers['X-Auth-Token'] = auth_token
      render json: student_as_json(student), status: :created
    else
      render json: { errors: student.errors.full_messages }, status: :method_not_allowed
    end
  end

  def destroy
    token = request.headers['Authorization']&.split&.last

    return render json: { error: 'Unauthorized' }, status: :unauthorized unless token

    student = Student.find_by(id: params[:id])
    return render json: { error: 'Bad student id' }, status: :bad_request unless student

    unless ActiveSupport::SecurityUtils.secure_compare(student.auth_token.to_s, token.to_s)
      return render json: { error: 'Unauthorized' }, status: :unauthorized
    end

    student.destroy!
    head :no_content
  end

  private

  def student_params
    params.require(:student).permit(:first_name, :last_name, :surname, :school_id, :school_class_id)
  end

  def generate_token(student_id)
    secret = Rails.application.credentials.student_token_salt || 'test_salt'
    Digest::SHA256.hexdigest("#{student_id}#{secret}")
  end

  def student_as_json(student)
    {
      id: student.id,
      first_name: student.first_name,
      last_name: student.last_name,
      surname: student.surname,
      class_id: student.school_class_id,
      school_id: student.school_id
    }
  end
end