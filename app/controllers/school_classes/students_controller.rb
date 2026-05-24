module SchoolClasses
  class StudentsController < ApplicationController
    def index
      school = School.find_by(id: params[:school_id])
      unless school
        return render json: {
          errors: [{ code: 'not_found', message: 'School not found' }]
        }, status: :not_found
      end

      klass = school.school_classes.find_by(id: params[:school_class_id])
      unless klass
        return render json: {
          errors: [{ code: 'not_found', message: 'Class not found' }]
        }, status: :not_found
      end

      students = klass.students
      render json: { data: students.map { |s| student_as_json(s) } }
    end

    private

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
end