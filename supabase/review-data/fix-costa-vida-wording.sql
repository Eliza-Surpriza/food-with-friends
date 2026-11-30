-- Refresh the Costa Vida gluten wording without changing publication or review status.
-- Edit history: 2026-11-30 11:29 America/Denver - Repair stored text and remove
-- quotation marks from the AI-facing wording note to prevent malformed output.

update public.menu_facts
set statement = U&'Costa Vida says: "We are proud to offer many gluten-friendly options to our guests through entr\00E9e customization. While we have processes in place to reduce gluten coming in contact with your food, we cannot guarantee zero contamination due to the potential of flour in the air."',
    uncertainty_notes = 'Use the Costa Vida term gluten-friendly; do not describe the option as gluten-free. The restaurant-wide flour-in-the-air warning also applies.'
where id = 'cv-review-fact-gluten-air';

update public.menu_facts
set statement = U&'The Provo pickup listing names this option Gluten-friendly Corn Tortilla. Costa Vida says it offers many gluten-friendly options through entr\00E9e customization, but cannot guarantee zero contamination due to the potential of flour in the air.',
    uncertainty_notes = 'Use the Costa Vida term gluten-friendly; do not describe the option as gluten-free. The restaurant-wide flour-in-the-air warning also applies.'
where id = 'cv-review-fact-gluten-friendly-tortilla';
