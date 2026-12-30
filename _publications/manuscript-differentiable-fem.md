---
record_id: differentiable-fem
title: "Learning constitutive parameters of unsaturated clayey soils from image data via a differentiable finite element model"
collection: publications
category: manuscripts
status: in_preparation
display_order: 1
authors: "Zhang, C., Zuo, X., Yang, Y."
full_author_names: ["Chao Zhang", "Xiangyi Zuo", "Yuhan Yang"]
et_al: true
authors_provisional: true
corresponding_authors: ["Yang, Y."]
correspondence_source: "Provisional author order and corresponding author supplied by Yuhan Yang for the local preview."
permalink: /publication/manuscript-differentiable-fem/
---

We use digital image correlation to measure displacement fields during diametral compression of unsaturated clay specimens. In the forward pass, the finite element model predicts the displacement field at each load increment. We then backpropagate the mean squared displacement error through the solver to compute its gradient with respect to the constitutive parameters. The optimizer uses this gradient to update the parameters.

We evaluate the method using the Duncan–Chang and modified Cam Clay models and apply it to calcium bentonite at different water contents.
