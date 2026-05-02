"""
Generate synthetic training data for PathFinder ML models.
Simulates 500+ student profiles with skills, interests, and career outcomes.
"""

import pandas as pd
import numpy as np
from pathlib import Path

# Set random seed for reproducibility
np.random.seed(42)

# Career track mapping
CAREER_TRACKS = {
    0: "Technology",
    1: "Healthcare",
    2: "Education",
    3: "Business",
    4: "Skilled Trades"
}

# Skill categories (10 quiz questions)
SKILL_QUESTIONS = {
    0: "Problem Solving",
    1: "Communication",
    2: "Technical Aptitude",
    3: "Creativity",
    4: "Leadership",
    5: "Analytical Skills",
    6: "Teamwork",
    7: "Attention to Detail",
    8: "Time Management",
    9: "Adaptability"
}

def generate_training_data(n_samples=500):
    """
    Generate synthetic training data for career classification.
    
    Args:
        n_samples (int): Number of student profiles to generate
        
    Returns:
        pd.DataFrame: Training dataset with features and labels
    """
    
    data = []
    
    for i in range(n_samples):
        # Generate quiz answers (0-4 scale for each skill)
        quiz_answers = np.random.randint(0, 5, size=10)
        
        # Generate career track based on skill pattern
        # Use weighted random selection to create realistic correlations
        if np.mean(quiz_answers[[2, 5]]) > 2.5:  # High tech + analytical
            track = np.random.choice([0, 3], p=[0.7, 0.3])  # Mostly tech
        elif np.mean(quiz_answers[[1, 4, 6]]) > 2.5:  # High communication + leadership + teamwork
            track = np.random.choice([3, 4], p=[0.6, 0.4])  # Mostly business
        elif np.mean(quiz_answers[[1, 4]]) > 2.5 and quiz_answers[2] < 2:  # High comm + leadership, low tech
            track = 2  # Education
        elif quiz_answers[2] > 3:  # Very high technical aptitude
            track = np.random.choice([0, 4], p=[0.8, 0.2])  # Mostly tech
        else:
            track = np.random.choice([1, 4], p=[0.5, 0.5])  # Healthcare or Trades
        
        # Add some noise (random assignment for 15% of data)
        if np.random.random() < 0.15:
            track = np.random.randint(0, 5)
        
        # Education level
        education_level = np.random.choice([0, 1, 2], p=[0.2, 0.5, 0.3])  # 0=high school, 1=some college, 2=college
        
        # Age (17-25)
        age = np.random.randint(17, 26)
        
        # Hours studied per week
        hours_studied = np.random.randint(0, 30)
        
        # Quiz score (0-100)
        quiz_score = np.mean(quiz_answers) * 20  # Convert to 0-100 scale
        quiz_score += np.random.normal(0, 10)  # Add noise
        quiz_score = np.clip(quiz_score, 0, 100)
        
        # Days active per week
        days_active = np.random.randint(1, 8)
        
        # Create feature vector
        features = list(quiz_answers) + [education_level, age, hours_studied, quiz_score, days_active]
        
        data.append({
            'feature_0': quiz_answers[0],
            'feature_1': quiz_answers[1],
            'feature_2': quiz_answers[2],
            'feature_3': quiz_answers[3],
            'feature_4': quiz_answers[4],
            'feature_5': quiz_answers[5],
            'feature_6': quiz_answers[6],
            'feature_7': quiz_answers[7],
            'feature_8': quiz_answers[8],
            'feature_9': quiz_answers[9],
            'education_level': education_level,
            'age': age,
            'hours_studied': hours_studied,
            'quiz_score': quiz_score,
            'days_active': days_active,
            'career_track': track
        })
    
    df = pd.DataFrame(data)
    return df


def generate_readiness_data(n_samples=200):
    """
    Generate synthetic data for readiness prediction (how many weeks to job readiness).
    
    Args:
        n_samples (int): Number of samples to generate
        
    Returns:
        pd.DataFrame: Readiness dataset
    """
    
    data = []
    
    for i in range(n_samples):
        hours_per_day = np.random.uniform(1, 4)
        skills_completed = np.random.randint(0, 10)
        quiz_average = np.random.uniform(50, 100)
        days_active_per_week = np.random.uniform(1, 7)
        
        # Calculate weeks to readiness (inverse relationship with effort)
        # Higher effort = fewer weeks needed
        base_weeks = 26  # ~6 months baseline
        
        effort_score = (
            (hours_per_day / 4) * 0.3 +
            (skills_completed / 10) * 0.3 +
            (quiz_average / 100) * 0.2 +
            (days_active_per_week / 7) * 0.2
        )
        
        weeks_to_readiness = base_weeks * (1 - effort_score)
        weeks_to_readiness = max(4, weeks_to_readiness)  # Minimum 4 weeks
        weeks_to_readiness += np.random.normal(0, 2)  # Add noise
        
        data.append({
            'hours_per_day': hours_per_day,
            'skills_completed': skills_completed,
            'quiz_average': quiz_average,
            'days_active_per_week': days_active_per_week,
            'weeks_to_readiness': weeks_to_readiness
        })
    
    df = pd.DataFrame(data)
    return df


def save_datasets():
    """Generate and save both training datasets."""
    
    # Create data directory if it doesn't exist
    data_dir = Path(__file__).parent / 'data'
    data_dir.mkdir(exist_ok=True)
    
    # Generate and save career classification dataset
    print("Generating career classification dataset...")
    career_df = generate_training_data(500)
    career_df.to_csv(data_dir / 'career_training_data.csv', index=False)
    print(f"✓ Saved {len(career_df)} career profiles to: {data_dir / 'career_training_data.csv'}")
    print(f"  Columns: {list(career_df.columns)}")
    print(f"  Career distribution:\n{career_df['career_track'].value_counts().sort_index().to_dict()}\n")
    
    # Generate and save readiness prediction dataset
    print("Generating readiness prediction dataset...")
    readiness_df = generate_readiness_data(200)
    readiness_df.to_csv(data_dir / 'readiness_training_data.csv', index=False)
    print(f"✓ Saved {len(readiness_df)} readiness records to: {data_dir / 'readiness_training_data.csv'}")
    print(f"  Columns: {list(readiness_df.columns)}")
    print(f"  Weeks to readiness range: {readiness_df['weeks_to_readiness'].min():.1f} - {readiness_df['weeks_to_readiness'].max():.1f} weeks\n")
    
    return career_df, readiness_df


if __name__ == "__main__":
    print("=" * 70)
    print("PathFinder: ML Training Data Generation")
    print("=" * 70)
    print()
    
    career_df, readiness_df = save_datasets()
    
    print("=" * 70)
    print("Data generation complete!")
    print("=" * 70)
