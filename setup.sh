#!/bin/bash

echo "🏫 Acadify Setup Script"
echo "======================"
echo ""
echo "This script will help you set up Acadify with Appwrite."
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed. Please install Flutter first."
    echo "Visit: https://docs.flutter.dev/get-started/install"
    exit 1
fi

echo "✅ Flutter found"

# Get dependencies
echo ""
echo "📦 Installing dependencies..."
flutter pub get

if [ $? -eq 0 ]; then
    echo "✅ Dependencies installed successfully"
else
    echo "❌ Failed to install dependencies"
    exit 1
fi

echo ""
echo "🔧 Appwrite Configuration Needed"
echo "================================="
echo ""
echo "To complete the setup, you need to:"
echo ""
echo "1. Create an Appwrite account at https://appwrite.io/"
echo "2. Create a new project"
echo "3. Set up a database with a 'users' collection"
echo "4. Configure the following collection attributes:"
echo "   - userId (string, required)"
echo "   - email (string, required)" 
echo "   - role (enum: student,parent,teacher,admin, required)"
echo "   - schoolId (string, required)"
echo "   - status (enum: active,inactive, required)"
echo "   - name (string, optional)"
echo "   - phoneNumber (string, optional)"
echo ""
echo "5. Update lib/core/constants.dart with your Appwrite credentials:"
echo "   - Replace 'YOUR_PROJECT_ID' with your Appwrite project ID"
echo "   - Replace 'YOUR_DATABASE_ID' with your database ID"
echo "   - Update the endpoint if using self-hosted Appwrite"
echo ""
echo "6. Create user accounts via Appwrite console (no public signup)"
echo ""
echo "📱 To run the app:"
echo "flutter run"
echo ""
echo "🎯 Test Login Credentials (create these in Appwrite):"
echo "Admin: admin@school.com"
echo "Teacher: teacher@school.com" 
echo "Student: student@school.com"
echo "Parent: parent@school.com"
echo ""
echo "📚 For more details, see README.md"
echo ""
echo "✨ Setup complete! Happy coding with Acadify!"
