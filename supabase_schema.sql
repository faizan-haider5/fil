-- ==========================================
-- EXCELLENT SCIENCE ACADEMY CHINIOT
-- Supabase Schema DDL & RLS Policies
-- Mirror of SQLite client cache
-- ==========================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ------------------------------------------
-- 1. DATABASE TABLES DEFINITION
-- ------------------------------------------

-- 1. Admins Table
CREATE TABLE public.admins (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username TEXT UNIQUE NOT NULL,
    mobile_number TEXT UNIQUE NOT NULL,
    auth_user_id UUID UNIQUE, -- Matches auth.users.id
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    is_deleted BOOLEAN DEFAULT false NOT NULL
);

-- 2. Teachers Table
CREATE TABLE public.teachers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    mobile_number TEXT UNIQUE NOT NULL,
    auth_user_id UUID UNIQUE, -- Matches auth.users.id
    assigned_subject TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    is_deleted BOOLEAN DEFAULT false NOT NULL
);

-- 3. Teacher Subject Authorization Table
CREATE TABLE public.teacher_subject_authorization (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    teacher_id UUID NOT NULL REFERENCES public.teachers(id) ON DELETE CASCADE,
    subject TEXT NOT NULL,
    granted_by UUID NOT NULL REFERENCES public.admins(id),
    granted_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    revoked_at TIMESTAMP WITH TIME ZONE, -- Nullable (null = active)
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    is_deleted BOOLEAN DEFAULT false NOT NULL
);

-- 4. Students Table
CREATE TABLE public.students (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    roll_number TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    father_name TEXT NOT NULL,
    class INTEGER NOT NULL CHECK (class IN (9, 10)),
    section TEXT NOT NULL CHECK (section IN ('Boys', 'Girls')),
    optional_group TEXT NOT NULL CHECK (optional_group IN ('Biology', 'Computer Science')),
    parent_mobile TEXT NOT NULL,
    fee_category TEXT NOT NULL CHECK (fee_category IN ('Regular', 'Concession', 'Free')),
    concession_amount NUMERIC,
    concession_reason TEXT,
    free_reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    is_deleted BOOLEAN DEFAULT false NOT NULL
);

-- 5. Parents Table
CREATE TABLE public.parents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    mobile_number TEXT UNIQUE NOT NULL,
    auth_user_id UUID UNIQUE, -- Matches auth.users.id
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    is_deleted BOOLEAN DEFAULT false NOT NULL
);

-- 6. Attendance Table
CREATE TABLE public.attendance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id UUID NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    date TEXT NOT NULL, -- Format YYYY-MM-DD
    status TEXT NOT NULL CHECK (status IN ('Present', 'Absent', 'Leave')),
    marked_by UUID NOT NULL REFERENCES public.teachers(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    is_deleted BOOLEAN DEFAULT false NOT NULL,
    UNIQUE (student_id, date)
);

-- 7. Fees Table
CREATE TABLE public.fees (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id UUID NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    month TEXT NOT NULL,
    year INTEGER NOT NULL,
    amount_due NUMERIC NOT NULL,
    amount_paid NUMERIC NOT NULL DEFAULT 0,
    status TEXT NOT NULL CHECK (status IN ('Paid', 'Unpaid', 'Partial')),
    payment_date TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    is_deleted BOOLEAN DEFAULT false NOT NULL,
    UNIQUE (student_id, month, year)
);

-- 8. Exams Table
CREATE TABLE public.exams (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    exam_type TEXT NOT NULL CHECK (exam_type IN ('Weekly', 'Monthly', 'Series')),
    academic_session TEXT NOT NULL,
    month TEXT NOT NULL,
    week_number INTEGER, -- Nullable, only for Weekly Test
    exam_name TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    is_deleted BOOLEAN DEFAULT false NOT NULL
);

-- 9. Marks Table
CREATE TABLE public.marks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    exam_id UUID NOT NULL REFERENCES public.exams(id) ON DELETE CASCADE,
    student_id UUID NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    subject TEXT NOT NULL,
    marks_obtained NUMERIC NOT NULL,
    total_marks NUMERIC NOT NULL,
    entered_by UUID NOT NULL REFERENCES public.teachers(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    is_deleted BOOLEAN DEFAULT false NOT NULL,
    UNIQUE (exam_id, student_id, subject)
);

-- 10. Salary Records Table
CREATE TABLE public.salary_records (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    teacher_id UUID NOT NULL REFERENCES public.teachers(id) ON DELETE CASCADE,
    month TEXT NOT NULL,
    year INTEGER NOT NULL,
    total_fee_collection NUMERIC NOT NULL,
    academy_share NUMERIC NOT NULL, -- 33%
    remaining_pool NUMERIC NOT NULL, -- 67%
    subject_share_amount NUMERIC NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('Paid', 'Pending')),
    generated_date TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    is_deleted BOOLEAN DEFAULT false NOT NULL,
    UNIQUE (teacher_id, month, year)
);

-- 11. Expenses Table
CREATE TABLE public.expenses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    amount NUMERIC NOT NULL,
    category TEXT NOT NULL,
    date TEXT NOT NULL, -- Format YYYY-MM-DD
    added_by UUID NOT NULL REFERENCES public.admins(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    is_deleted BOOLEAN DEFAULT false NOT NULL
);

-- ------------------------------------------
-- 2. TRIGGER FOR AUTOMATIC UPDATED_AT
-- ------------------------------------------
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = timezone('utc'::text, now());
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply trigger to all tables
CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.admins FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.teachers FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.teacher_subject_authorization FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.students FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.parents FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.attendance FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.fees FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.exams FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.marks FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.salary_records FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.expenses FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ------------------------------------------
-- 3. SECURITY HELPER FUNCTIONS
-- ------------------------------------------

-- Helper to check if current auth.uid() is Admin
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.admins
        WHERE auth_user_id = auth.uid() AND is_deleted = false
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Helper to get the teacher UUID for current auth.uid()
CREATE OR REPLACE FUNCTION public.get_teacher_id()
RETURNS UUID AS $$
DECLARE
    v_id UUID;
BEGIN
    SELECT id INTO v_id FROM public.teachers
    WHERE auth_user_id = auth.uid() AND is_deleted = false;
    RETURN v_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Helper to check if teacher is authorized to enter marks for a subject
CREATE OR REPLACE FUNCTION public.is_teacher_authorized_for_subject(t_id UUID, sub TEXT)
RETURNS BOOLEAN AS $$
BEGIN
    -- Check if it is the teacher's main assigned subject
    IF EXISTS (SELECT 1 FROM public.teachers WHERE id = t_id AND assigned_subject = sub AND is_deleted = false) THEN
        RETURN true;
    END IF;

    -- Check active temporary authorizations
    RETURN EXISTS (
        SELECT 1 FROM public.teacher_subject_authorization
        WHERE teacher_id = t_id AND subject = sub AND revoked_at IS NULL AND is_deleted = false
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Helper to get parent mobile number for current auth.uid()
CREATE OR REPLACE FUNCTION public.get_parent_mobile()
RETURNS TEXT AS $$
DECLARE
    v_mobile TEXT;
BEGIN
    SELECT mobile_number INTO v_mobile FROM public.parents
    WHERE auth_user_id = auth.uid() AND is_deleted = false;
    RETURN v_mobile;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ------------------------------------------
-- 4. ROW LEVEL SECURITY (RLS) POLICIES
-- ------------------------------------------

-- Enable RLS on all tables
ALTER TABLE public.admins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.teachers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.teacher_subject_authorization ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.students ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.parents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.fees ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exams ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.marks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.salary_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.expenses ENABLE ROW LEVEL SECURITY;

-- == 4.1 admins Policies ==
CREATE POLICY "Admins full access" ON public.admins
    AS DEFINITIVE FOR ALL TO authenticated USING (public.is_admin());

-- == 4.2 teachers Policies ==
CREATE POLICY "Admin full access" ON public.teachers
    AS DEFINITIVE FOR ALL TO authenticated USING (public.is_admin());
CREATE POLICY "Teacher/Parent read access" ON public.teachers
    FOR SELECT TO authenticated USING (true); -- Allow teachers/parents to read teacher lists

-- == 4.3 teacher_subject_authorization Policies ==
CREATE POLICY "Admin full access" ON public.teacher_subject_authorization
    AS DEFINITIVE FOR ALL TO authenticated USING (public.is_admin());
CREATE POLICY "Teacher read their own authorizations" ON public.teacher_subject_authorization
    FOR SELECT TO authenticated USING (teacher_id = public.get_teacher_id());

-- == 4.4 students Policies ==
CREATE POLICY "Admin full access" ON public.students
    AS DEFINITIVE FOR ALL TO authenticated USING (public.is_admin());
CREATE POLICY "Teacher read access" ON public.students
    FOR SELECT TO authenticated USING (public.get_teacher_id() IS NOT NULL);
CREATE POLICY "Parent read child student profile" ON public.students
    FOR SELECT TO authenticated USING (parent_mobile = public.get_parent_mobile());

-- == 4.5 parents Policies ==
CREATE POLICY "Admin full access" ON public.parents
    AS DEFINITIVE FOR ALL TO authenticated USING (public.is_admin());
CREATE POLICY "Parent read own record" ON public.parents
    FOR SELECT TO authenticated USING (auth_user_id = auth.uid());

-- == 4.6 attendance Policies ==
CREATE POLICY "Admin full access" ON public.attendance
    AS DEFINITIVE FOR ALL TO authenticated USING (public.is_admin());
CREATE POLICY "Teacher read all attendance" ON public.attendance
    FOR SELECT TO authenticated USING (public.get_teacher_id() IS NOT NULL);
CREATE POLICY "Teacher write their own attendance" ON public.attendance
    FOR INSERT TO authenticated WITH CHECK (marked_by = public.get_teacher_id());
CREATE POLICY "Teacher update their own attendance" ON public.attendance
    FOR UPDATE TO authenticated USING (marked_by = public.get_teacher_id());
CREATE POLICY "Parent read child attendance" ON public.attendance
    FOR SELECT TO authenticated USING (
        student_id IN (SELECT id FROM public.students WHERE parent_mobile = public.get_parent_mobile())
    );

-- == 4.7 fees Policies ==
CREATE POLICY "Admin full access" ON public.fees
    AS DEFINITIVE FOR ALL TO authenticated USING (public.is_admin());
CREATE POLICY "Parent read child fees" ON public.fees
    FOR SELECT TO authenticated USING (
        student_id IN (SELECT id FROM public.students WHERE parent_mobile = public.get_parent_mobile())
    );

-- == 4.8 exams Policies ==
CREATE POLICY "Admin full access" ON public.exams
    AS DEFINITIVE FOR ALL TO authenticated USING (public.is_admin());
CREATE POLICY "Teacher/Parent read exams" ON public.exams
    FOR SELECT TO authenticated USING (true); -- Exams metadata is public to logged in users

-- == 4.9 marks Policies ==
CREATE POLICY "Admin full access" ON public.marks
    AS DEFINITIVE FOR ALL TO authenticated USING (public.is_admin());
CREATE POLICY "Teacher read all marks" ON public.marks
    FOR SELECT TO authenticated USING (public.get_teacher_id() IS NOT NULL);
CREATE POLICY "Teacher write authorized marks" ON public.marks
    FOR INSERT TO authenticated WITH CHECK (
        entered_by = public.get_teacher_id() AND
        public.is_teacher_authorized_for_subject(public.get_teacher_id(), subject)
    );
CREATE POLICY "Teacher update their own marks" ON public.marks
    FOR UPDATE TO authenticated USING (
        entered_by = public.get_teacher_id() AND
        public.is_teacher_authorized_for_subject(public.get_teacher_id(), subject)
    );
CREATE POLICY "Parent read child marks" ON public.marks
    FOR SELECT TO authenticated USING (
        student_id IN (SELECT id FROM public.students WHERE parent_mobile = public.get_parent_mobile())
    );

-- == 4.10 salary_records Policies ==
CREATE POLICY "Admin full access" ON public.salary_records
    AS DEFINITIVE FOR ALL TO authenticated USING (public.is_admin());
CREATE POLICY "Teacher read own salary" ON public.salary_records
    FOR SELECT TO authenticated USING (teacher_id = public.get_teacher_id());

-- == 4.11 expenses Policies ==
CREATE POLICY "Admin full access" ON public.expenses
    AS DEFINITIVE FOR ALL TO authenticated USING (public.is_admin());
-- Note: Teachers and Parents have NO read/write access to academy expenses.
