-- Sample seed data for development and testing
-- This creates a test user and sample todos

-- Insert test user
-- Password: 'password123' (hashed with Werkzeug)
INSERT INTO users (username, email, password_hash)
VALUES
    ('testuser', 'testuser@example.com', 'pbkdf2:sha256:600000$randomsalt$hashedpassword'),
    ('admin', 'admin@example.com', 'pbkdf2:sha256:600000$randomsalt$hashedpassword'),
    ('demo', 'demo@example.com', 'pbkdf2:sha256:600000$randomsalt$hashedpassword')
ON CONFLICT (username) DO NOTHING;

-- Insert sample todos for testuser (user_id = 1)
INSERT INTO todos (user_id, title, description, completed, priority, category, due_date)
VALUES
    -- High priority tasks
    (1, 'Complete CloudBees Unify setup', 'Set up all 8 repositories and configure CI/CD workflows', false, 'high', 'work', CURRENT_TIMESTAMP + INTERVAL '2 days'),
    (1, 'Review Smart Tests documentation', 'Read through PTS V2 documentation and integration guide', false, 'high', 'work', CURRENT_TIMESTAMP + INTERVAL '1 day'),
    (1, 'Deploy to Dev environment', 'Push code and verify Kubernetes deployment', false, 'high', 'work', CURRENT_TIMESTAMP + INTERVAL '3 days'),

    -- Medium priority tasks
    (1, 'Write unit tests', 'Add pytest tests for all API endpoints', false, 'medium', 'work', CURRENT_TIMESTAMP + INTERVAL '5 days'),
    (1, 'Configure Feature Management', 'Set up Cask and create feature flags', false, 'medium', 'work', CURRENT_TIMESTAMP + INTERVAL '7 days'),
    (1, 'Buy groceries', 'Milk, eggs, bread, vegetables', false, 'medium', 'personal', CURRENT_TIMESTAMP + INTERVAL '1 day'),
    (1, 'Schedule team meeting', 'Sync with Dinesh and Anudeep on progress', false, 'medium', 'work', CURRENT_TIMESTAMP + INTERVAL '2 days'),

    -- Low priority tasks
    (1, 'Read CloudBees blog', 'Latest posts on DevOps best practices', false, 'low', 'learning', NULL),
    (1, 'Update documentation', 'Add architecture diagrams to README', false, 'low', 'work', CURRENT_TIMESTAMP + INTERVAL '10 days'),
    (1, 'Clean desk', 'Organize workspace', false, 'low', 'personal', NULL),

    -- Completed tasks
    (1, 'Create GitHub repositories', '8 repos created with submodule structure', true, 'high', 'work', CURRENT_TIMESTAMP - INTERVAL '2 days'),
    (1, 'Build backend API', 'Flask REST API with 8 endpoints complete', true, 'high', 'work', CURRENT_TIMESTAMP - INTERVAL '1 day'),
    (1, 'Build frontend UI', 'Responsive UI with feature flags', true, 'high', 'work', CURRENT_TIMESTAMP - INTERVAL '1 day')
ON CONFLICT DO NOTHING;

-- Insert sample todos for admin user (user_id = 2)
INSERT INTO todos (user_id, title, description, completed, priority, category)
VALUES
    (2, 'Review project architecture', 'Conduct architecture review with team', false, 'high', 'work'),
    (2, 'Approve deployment to production', 'Review changes and approve prod deployment', false, 'high', 'work'),
    (2, 'Prepare demo for stakeholders', 'Create presentation showing Unify features', false, 'medium', 'work')
ON CONFLICT DO NOTHING;

-- Verify data insertion
SELECT 'Sample data inserted successfully!' AS status,
       (SELECT COUNT(*) FROM users) AS total_users,
       (SELECT COUNT(*) FROM todos) AS total_todos;
