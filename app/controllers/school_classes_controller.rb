class SchoolClassesController < ApplicationController
  def index
    school = School.find_by(id: params[:school_id])
    unless school
      return render json: { errors: [{ code: 'not_found', message: 'School not found' }] }, status: :not_found
    end

    classes = school.school_classes.order(:number, :letter)

    render json: {
      data: classes.map { |klass|
        {
          id: klass.id,
          number: klass.number,
          letter: klass.letter,
          students_count: klass.students.count
        }
      }
    }
  end
end