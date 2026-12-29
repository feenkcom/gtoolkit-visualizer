Class {
	#name : #GtSequenceDiagramMessageEdgeElement,
	#superclass : #BlLineElement,
	#traits : 'TGtWithSequenceDiagramMessageViewModel',
	#classTraits : 'TGtWithSequenceDiagramMessageViewModel classTrait',
	#instVars : [
		'styleCommonAptitude',
		'labelElement'
	],
	#category : #'GToolkit-SequenceDiagram-UI'
}

{ #category : #initialization }
GtSequenceDiagramMessageEdgeElement >> defaultBorder [
	^ BlBorder builder
		paint: self defaultColor;
		width: GtSequenceDiagramUtility messageLineWidth;
		build
]

{ #category : #initialization }
GtSequenceDiagramMessageEdgeElement >> defaultColor [
	^ self theme status neutralBorderColor
]

{ #category : #testing }
GtSequenceDiagramMessageEdgeElement >> hasInspecteableModel [
	^ self hasMessageViewModel and: [ self messageViewModel hasModel ]
]

{ #category : #initialization }
GtSequenceDiagramMessageEdgeElement >> initialize [
	super initialize.
	self initializeHead.
	self initializeStyle.
	self initializeEventHandlers.
	self styleDefault
]

{ #category : #initialization }
GtSequenceDiagramMessageEdgeElement >> initializeEventHandlers [
	self when: BlClickEvent do: [ :anEvent | self onMouseClick: anEvent ]
]

{ #category : #initialization }
GtSequenceDiagramMessageEdgeElement >> initializeHead [
]

{ #category : #initialization }
GtSequenceDiagramMessageEdgeElement >> initializeStyle [
	self
		aptitude: (BrStyleCommonAptitude new
				hovered: [ :aStyle | aStyle do: [ self styleHovered ] after: [ self styleDefault ] ])
]

{ #category : #initialization }
GtSequenceDiagramMessageEdgeElement >> newLabelElement [
	| aLabel aForeground |
	aLabel := GtSequenceDiagramMessageLabelElement new
			constraintsDo: [ :c | 
				c ignoreByLayout.
				c ignored horizontal alignCenter.
				c ignored vertical alignCenter.
				c margin: (BlInsets bottom: 24) ].
	aForeground := ((self states hasState: BlElementState hovered)
			and: [ self hasInspecteableModel ])
			ifTrue: [ GtSequenceDiagramUtility hoveredBackgroundColor ]
			ifFalse: [ self theme label defaultTextForeground ].
	aLabel foreground: aForeground.
	^ aLabel
]

{ #category : #'api - message view model' }
GtSequenceDiagramMessageEdgeElement >> onMessageViewModelChanged [
	self updateElement
]

{ #category : #'private - event handling' }
GtSequenceDiagramMessageEdgeElement >> onMouseClick: anEvent [
	self hasInspecteableModel ifFalse: [ ^ self ].

	self phlow spawnObject: self messageViewModel model
]

{ #category : #layout }
GtSequenceDiagramMessageEdgeElement >> spacingAbove [
	^ nil
]

{ #category : #'private - styling' }
GtSequenceDiagramMessageEdgeElement >> styleDefault [
	self border: self defaultBorder.
	labelElement
		ifNotNil: [ :aLabel | aLabel foreground: self theme label defaultTextForeground ].
	toHead ifNil: [ ^ self ].
	toHead background: self defaultColor.
	toHead border: (self defaultBorder copyWithPaint: self defaultColor asBlPaint)
]

{ #category : #'private - styling' }
GtSequenceDiagramMessageEdgeElement >> styleHovered [
	self hasInspecteableModel ifFalse: [ ^ self ].
	labelElement
		ifNotNil: [ :aLabel | aLabel foreground: GtSequenceDiagramUtility hoveredBackgroundColor ].
	toHead ifNil: [ ^ self ].
	toHead background: GtSequenceDiagramUtility hoveredBackgroundColor.
	toHead
		border: (BlBorder builder
				paint: GtSequenceDiagramUtility hoveredBackgroundColor;
				width: 2;
				build)
]

{ #category : #'private - updating' }
GtSequenceDiagramMessageEdgeElement >> updateElement [
	| aName |
	aName := self hasMessageViewModel
			ifTrue: [ self messageViewModel name
					ifNil: [ '' ]
					ifNotNil: [ :aValue | aValue asString ] ]
			ifFalse: [ '' ].
	aName
		ifEmpty: [ labelElement
				ifNotNil: [ :aLabel | 
					self removeChild: aLabel.
					labelElement := nil ].
			^ self ].
	labelElement
		ifNil: [ labelElement := self newLabelElement.
			self addChild: labelElement ].
	labelElement
		text: aName;
		intermediary: self messageViewModel message intermediary
]
